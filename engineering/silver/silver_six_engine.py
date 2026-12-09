"""Approved BR-SILVER-SIX-v1 dry-run engine. No Delta/table/file writer is implemented.
Shared by generated notebooks; existing Customers implementation is not modified.
"""
from datetime import datetime, timezone, date
from decimal import Decimal
import hashlib
import json
from pyspark.sql import functions as F, types as T, Window
from pyspark import StorageLevel
from delta.tables import DeltaTable

ENGINE_VERSION = "BR-SILVER-SIX-v1-engine-v1"
WS_CLASS = r"\u0009-\u000D\u0020\u0085\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000"
OUTER_WS_PATTERN = rf"^[{WS_CLASS}]+|[{WS_CLASS}]+$"
JSON_OPTIONS = {"ignoreNullFields":"false", "timeZone":"UTC", "timestampFormat":"yyyy-MM-dd'T'HH:mm:ss.SSSSSSXXX"}
DIRECT_PARENTS = {"Customers":[],"Products":[],"Stores":[],"Promotions":[],
    "Sales":["Customers","Products","Stores","Promotions"],"Targets":["Stores"],
    "Returns":["Sales","Customers","Products"]}

def simple_type(value):
    return {"integer":"int","long":"bigint"}.get(value,value)

def schema_for(table, output=False, test=False):
    fields=[]
    for name, raw_type in TABLE_SPECS[table]["source_types"].items():
        dtype=TABLE_SPECS[table]["target_types"].get(name,raw_type) if output else raw_type
        dtype={"int":"integer","bigint":"long"}.get(dtype,dtype)
        fields.append({"name":name,"type":dtype,"nullable":True,"metadata":{}})
    if test:fields.append({"name":"_test_case","type":"string","nullable":True,"metadata":{}})
    return T.StructType.fromJson({"type":"struct","fields":fields})

def flag(expr):return F.coalesce(expr,F.lit(False))

def codes(pairs):
    expressions=[F.when(flag(condition),F.lit(code)).otherwise(F.lit(None).cast("string")) for condition,code in pairs]
    if not expressions:return F.array().cast("array<string>")
    return F.array_sort(F.array_distinct(F.filter(F.array(*expressions),lambda item:item.isNotNull())))

def key_eligible(table):
    result=F.lit(True)
    for k in TABLE_SPECS[table]["keys"]:
        result=result & F.col(k).isNotNull()
        if TABLE_SPECS[table]["source_types"][k]=="string":result=result & (F.length(k)>0)
    return flag(result)

def classify(table, raw, refs, as_of_utc, test=False):
    """Preserve every occurrence; classify all hard/warning reasons without row filtering."""
    spec=TABLE_SPECS[table];columns=list(spec['source_types'])
    actual={f.name:f.dataType.simpleString() for f in raw.schema.fields if f.name!='_test_case'}
    expected={n:simple_type(t) for n,t in spec['source_types'].items()}
    if actual!=expected or (not test and '_test_case' in raw.columns):
        raise RuntimeError(f"{table} schema drift; no automatic schema evolution")
    df=(raw.withColumn('_raw_record',F.struct(*[F.col(n) for n in columns]))
        .withColumn('_raw_json',F.to_json(F.col('_raw_record'),JSON_OPTIONS))
        .withColumn('_source_record_hash',F.sha2('_raw_json',256))
        .withColumn('_raw_key_json',F.to_json(F.struct(*[F.col(k) for k in spec['keys']]),JSON_OPTIONS)))
    errors=[];warnings=[]
    for n,t in spec['source_types'].items():
        if t=='string':
            cleaned=F.regexp_replace(F.col(n),OUTER_WS_PATTERN,'')
            if n in spec['descriptions']:
                cleaned=F.when(F.length(cleaned)==0,F.lit(None).cast('string')).otherwise(cleaned)
            df=df.withColumn(n,cleaned)
    for n,target_type in spec['target_types'].items():
        original=F.col('_raw_record.'+n)
        casted=F.expr(f"try_cast(`{n}` AS {target_type})")
        source_type=spec['source_types'][n]
        df=df.withColumn(n,casted)
        lost=original.isNotNull() & (F.col(n).isNull() | (F.col(n).cast(source_type)!=original))
        errors.append((lost,'CAST_LOSS_'+n.upper()))
    for k in spec['keys']:
        errors.append((F.col(k).isNull(),'KEY_NULL_'+k.upper()))
        if spec['source_types'][k]=='string':errors.append((F.col(k).isNotNull() & (F.length(k)==0),'KEY_BLANK_'+k.upper()))
    for n in spec['required']:
        if n not in spec['keys']:
            missing=F.col(n).isNull()
            if spec['source_types'][n]=='string':missing=missing | (F.length(n)==0)
            errors.append((missing,'REQUIRED_'+n.upper()))
    stats=(df.filter(key_eligible(table)).groupBy(*spec['keys'])
        .agg(F.count(F.lit(1)).alias('_key_group_size'),F.countDistinct('_raw_key_json').alias('_raw_key_forms')))
    df=(df.join(stats,spec['keys'],'left')
        .withColumn('_duplicate_key',flag(key_eligible(table) & (F.col('_key_group_size')>1)))
        .withColumn('_normalization_collision',flag(key_eligible(table) & (F.col('_raw_key_forms')>1))))
    errors += [(F.col('_duplicate_key'),'DUPLICATE_BUSINESS_KEY'),(F.col('_normalization_collision'),'KEY_NORMALIZATION_COLLISION')]
    for n in spec['descriptions']:warnings.append((F.col(n).isNull(),'MISSING_'+n.upper()))
    for n,observed in spec['domains'].items():
        warnings.append((F.col(n).isNotNull() & ~F.col(n).isin(*observed),'UNEXPECTED_'+n.upper()))
    for n in spec['money']:warnings.append((F.col(n)<0,'SIGNED_'+n.upper()+'_REVIEW'))

    def reference(frame,column,parent,pk):
        # refs are validated accepted candidates, never silently deduplicated raw keys.
        marker='_found_'+column;parent_key='_ref_'+column
        lookup=refs[parent].select(F.col(pk).alias(parent_key)).withColumn(marker,F.lit(True))
        frame=frame.join(lookup,frame[column]==lookup[parent_key],'left')
        present=F.col(column).isNotNull() & (F.length(F.col(column).cast('string'))>0)
        errors.append((present & F.col(marker).isNull(),'REFERENCE_MISSING_'+column.upper()))
        return frame.drop(parent_key)

    if table=='Customers':
        errors.append((F.col('Age')<0,'AGE_NEGATIVE'))
        warnings += [(F.col('Age').isNull(),'AGE_MISSING'),(F.col('Age')>120,'AGE_ABOVE_120'),
            (F.col('SignupDate').isNull(),'SIGNUP_DATE_MISSING'),(F.col('SignupDate')>F.lit(as_of_utc),'SIGNUP_DATE_FUTURE')]
    elif table=='Products':warnings.append((F.col('UnitCost')>F.col('UnitPrice'),'COST_ABOVE_PRICE'))
    elif table=='Stores':warnings += [(F.col('OpeningDate').isNull(),'OPENING_DATE_MISSING'),(F.col('OpeningDate')>F.lit(as_of_utc.date()),'OPENING_DATE_FUTURE')]
    elif table=='Promotions':
        errors += [(F.col('EndDate')<F.col('StartDate'),'PROMOTION_DATE_ORDER'),
            ((F.col('DiscountPercent')<0) | (F.col('DiscountPercent')>100),'PERCENT_RANGE'),
            (F.isnan(F.col('_raw_record.DiscountPercent')) | (F.abs(F.col('_raw_record.DiscountPercent'))==F.lit(float('inf'))),'PERCENT_NONFINITE')]
    elif table=='Sales':
        for col,parent,pk in [('CustomerID','Customers','CustomerID'),('ProductID','Products','ProductID'),('StoreID','Stores','StoreID'),('PromotionID','Promotions','PromotionID')]:df=reference(df,col,parent,pk)
        # Optional NULL promotion is valid; a present whitespace-only code remains a hard error.
        errors.append((F.col('PromotionID').isNotNull() & (F.length('PromotionID')==0),'PROMOTION_ID_BLANK'))
        promo=refs['Promotions'].select(F.col('PromotionID').alias('_promotion_key'),F.col('StartDate').alias('_promotion_start'),F.col('EndDate').alias('_promotion_end'),F.col('DiscountPercent').alias('_promotion_pct'))
        df=df.join(promo,df.PromotionID==promo._promotion_key,'left')
        warnings += [((F.to_date('Date')<F.col('_promotion_start')) | (F.to_date('Date')>F.col('_promotion_end')),'PROMOTION_PERIOD_MISMATCH'),
            (F.abs(F.col('Discount')-F.col('_promotion_pct')/F.lit(100))>F.lit(Decimal('0.000001')),'PROMOTION_DISCOUNT_MISMATCH'),
            (F.col('Quantity')<=0,'QUANTITY_ADJUSTMENT_REVIEW'),
            ((F.col('Discount')<0) | (F.col('Discount')>1),'DISCOUNT_OUTSIDE_CANDIDATE_RANGE')]
    elif table=='Returns':
        for col,parent,pk in [('SalesID','Sales','SalesID'),('CustomerID','Customers','CustomerID'),('ProductID','Products','ProductID')]:df=reference(df,col,parent,pk)
        sales=refs['Sales'].select(F.col('SalesID').alias('_sale_key'),F.col('CustomerID').alias('_sale_customer'),F.col('ProductID').alias('_sale_product'),F.col('Date').alias('_sale_date'),F.col('Quantity').alias('_sale_quantity'))
        df=df.join(sales,df.SalesID==sales._sale_key,'left')
        errors += [(F.col('CustomerID')!=F.col('_sale_customer'),'RETURN_CUSTOMER_MISMATCH'),
            (F.col('ProductID')!=F.col('_sale_product'),'RETURN_PRODUCT_MISMATCH'),
            (F.col('ReturnDate')<F.to_date('_sale_date'),'RETURN_BEFORE_SALE')]
        # Evaluate cumulative signed quantity over all structurally valid quantity/sale matches;
        # do not make a total pass by filtering other hard-error rows out first.
        structural=F.col('_sale_key').isNotNull() & F.col('ReturnQuantity').isNotNull()
        df=df.withColumn('_cumulative_return_quantity',F.sum(F.when(structural,F.col('ReturnQuantity'))).over(Window.partitionBy('SalesID')))
        warnings += [(F.col('ReturnQuantity')<=0,'RETURN_QUANTITY_ADJUSTMENT_REVIEW'),
            (F.col('_cumulative_return_quantity')>F.col('_sale_quantity'),'CUMULATIVE_RETURN_EXCEEDS_SALE')]
    elif table=='Targets':
        df=reference(df,'StoreID','Stores','StoreID')
        errors += [(F.dayofmonth('Month')!=1,'MONTH_GRAIN_INVALID'),(F.col('CustomerTarget')<0,'CUSTOMER_TARGET_NEGATIVE')]
    return (df.withColumn('_dq_error_codes',codes(errors)).withColumn('_dq_warning_codes',codes(warnings))
        .withColumn('_dq_error_reasons',F.transform(F.col('_dq_error_codes'),lambda code:F.regexp_replace(code,'_',' ')))),stats

def key_digest(df,columns):
    """SHA256 sorted per 256 hash buckets; collect <=256 summaries, never all million rows."""
    hashed=df.select(F.sha2(F.to_json(F.struct(*[F.col(n) for n in columns]),JSON_OPTIONS),256).alias('_h'))
    buckets=(hashed.withColumn('_bucket',F.substring('_h',1,2)).groupBy('_bucket')
        .agg(F.count(F.lit(1)).alias('_n'),F.sha2(F.concat_ws('',F.sort_array(F.collect_list('_h'))),256).alias('_digest'))
        .orderBy('_bucket').collect())
    payload=[(r['_bucket'],int(r['_n']),r['_digest']) for r in buckets]
    return hashlib.sha256(json.dumps(payload,separators=(',',':')).encode()).hexdigest()

class Node:
    def __init__(self,table,raw,classified,stats):
        self.table=table;self.raw=raw;self.classified=classified.persist(StorageLevel.MEMORY_AND_DISK);self.stats=stats
        self.accepted=self.classified.filter(F.size('_dq_error_codes')==0)
        self.quarantine=self.classified.filter(F.size('_dq_error_codes')>0)
        self._summary=None
    def summary(self):
        if self._summary is None:
            r=self.classified.agg(F.count(F.lit(1)).alias('n'),
                F.sum(F.when(F.size('_dq_error_codes')>0,1).otherwise(0)).alias('r'),
                F.sum(F.when(F.size('_dq_warning_codes')>0,1).otherwise(0)).alias('w')).first()
            N,R,W=int(r['n']),int(r['r'] or 0),int(r['w'] or 0);A=N-R
            ds=self.stats.filter(F.col('_key_group_size')>1).agg(F.count(F.lit(1)).alias('groups'),F.sum('_key_group_size').alias('records'),F.sum(F.col('_key_group_size')-1).alias('excess')).first()
            if self.accepted.count()!=A or self.quarantine.count()!=R:raise AssertionError('Input/accepted/quarantine partition does not balance')
            if self.accepted.groupBy(*TABLE_SPECS[self.table]['keys']).count().filter(F.col('count')>1).limit(1).count():raise AssertionError('Accepted duplicate key remains')
            self._summary={'input':N,'accepted':A,'rejected':R,'warning_rows':W,'duplicate_rows':int(ds['records'] or 0),
                'duplicate_excess':int(ds['excess'] or 0),'duplicate_groups':int(ds['groups']),
                'normalization_collision_groups':self.stats.filter(F.col('_raw_key_forms')>1).count(),
                'accepted_key_digest':key_digest(self.accepted,TABLE_SPECS[self.table]['keys'])}
        return self._summary

class SnapshotProvider:
    def __init__(self,spark,workspace_name,workspace_id,bronze_id,vector,as_of_utc):
        self.spark=spark;self.workspace_name=workspace_name;self.workspace_id=workspace_id;self.bronze_id=bronze_id
        self.vector=vector;self.as_of=as_of_utc;self.nodes={};self.schemas={}
    def get(self,table):
        if table in self.nodes:return self.nodes[table]
        refs={parent:self.get(parent).accepted for parent in DIRECT_PARENTS[table]}
        reference=f'`{self.workspace_name}`.`LH_Bronze`.`dbo`.`{table}`'
        info=registered_delta_location(self.spark,reference,self.workspace_id,self.bronze_id,{table})
        if info['delta_table_id']!=self.vector[table]['delta_table_id']:raise RuntimeError('Source Delta identity changed')
        raw=read_pinned_delta(self.spark,info['location'],int(self.vector[table]['version']))
        self.schemas[table]=hashlib.sha256(raw.schema.json().encode()).hexdigest()
        classified,stats=classify(table,raw,refs,self.as_of)
        node=Node(table,raw,classified,stats);self.nodes[table]=node
        return node
    def close(self):
        for node in self.nodes.values():node.classified.unpersist()

def make_lineaged_outputs(node,source_id,source_version,batch_id,rule_version,as_of_utc):
    df=node.classified.withColumn('_occurrence',F.row_number().over(Window.partitionBy('_raw_json').orderBy('_source_record_hash')))
    df=(df.withColumn('_batch_id',F.lit(batch_id)).withColumn('_source_delta_version',F.lit(source_version).cast('long'))
        .withColumn('_rule_version',F.lit(rule_version)).withColumn('_processed_at_utc',F.lit(as_of_utc).cast('timestamp'))
        .withColumn('_source_record_id',F.sha2(F.concat_ws('|',F.lit(source_id),F.lit(str(source_version)),F.col('_source_record_hash'),F.col('_occurrence').cast('string')),256)))
    lineage=['_batch_id','_source_delta_version','_rule_version','_source_record_id','_source_record_hash','_processed_at_utc','_dq_warning_codes']
    columns=list(TABLE_SPECS[node.table]['source_types'])
    accepted=df.filter(F.size('_dq_error_codes')==0).select(*columns,*lineage)
    quarantine=(df.filter(F.size('_dq_error_codes')>0).select(*lineage,
        F.lit('LH_Bronze.dbo.'+node.table).alias('_source_table'),F.lit('LH_Silver.dbo.Silver_'+node.table).alias('_destination_table'),
        '_raw_record',F.struct(*[F.col(n) for n in columns]).alias('_proposed_record'),'_dq_error_codes','_dq_error_reasons'))
    return df,accepted,quarantine

def synthetic_tests(spark,table):
    """Actual native Spark assertions against the same classifier; no source/table writes."""
    asof=datetime(2026,1,1,tzinfo=timezone.utc)
    base={
      'Customers':dict(CustomerID='C_SYN',CustomerName='Zo\u00eb  \u674e',Gender='Female',Age=42,City='Chennai',State='Tamil Nadu',Country='India',SignupDate=datetime(2020,1,1,1,2,3,123456,tzinfo=timezone.utc),Segment='Consumer'),
      'Products':dict(ProductID='P_SYN',ProductName='Caf\u00e9  Mug',Category='Books',SubCategory='Fiction',Brand='Apex',UnitCost=Decimal('12.340000'),UnitPrice=Decimal('20.000000')),
      'Stores':dict(StoreID='S_SYN',StoreName='Central',City='Chennai',State='Tamil Nadu',Region='South',StoreType='High Street',OpeningDate=date(2020,1,1)),
      'Promotions':dict(PromotionID='PR_SYN',PromotionName='Offer',PromotionType='Seasonal',StartDate=date(2020,1,1),EndDate=date(2020,1,31),DiscountPercent=10.0),
      'Sales':dict(SalesID='TX_SYN',Date=datetime(2020,1,15,1,2,3,123456,tzinfo=timezone.utc),CustomerID='C_SYN',ProductID='P_SYN',StoreID='S_SYN',PromotionID='PR_SYN',Quantity=2,UnitPrice=Decimal('20.000000'),Discount=Decimal('0.100000'),SalesAmount=Decimal('40.000000'),CostAmount=Decimal('24.680000')),
      'Returns':dict(ReturnID='R_SYN',SalesID='TX_SYN',ReturnDate=date(2020,1,16),CustomerID='C_SYN',ProductID='P_SYN',ReturnQuantity=1,ReturnReason='Changed Mind',RefundAmount=Decimal('20.0000')),
      'Targets':dict(Month=date(2020,1,1),StoreID='S_SYN',SalesTarget=Decimal('1000.0000'),ProfitTarget=Decimal('100.0000'),CustomerTarget=20)}
    def data_frame(t,rows,output=False,test=False):
        cols=list(TABLE_SPECS[t]['source_types']);schema=schema_for(t,output,test)
        values=[]
        for row in rows:
            vals=[]
            for n in cols:
                v=row[n];dtype=TABLE_SPECS[t]['target_types'].get(n,TABLE_SPECS[t]['source_types'][n]) if output else TABLE_SPECS[t]['source_types'][n]
                if v is not None and dtype.startswith('decimal'):v=Decimal(str(v))
                vals.append(v)
            if test:vals.append(row['_test_case'])
            values.append(tuple(vals))
        return spark.createDataFrame(values,schema)
    refs={t:data_frame(t,[row],True) for t,row in base.items()}
    # An existing alternative customer allows a true identity-mismatch test, not just an orphan.
    refs['Customers']=data_frame('Customers',[base['Customers'],dict(base['Customers'],CustomerID='C_OTHER')],True)
    cases=[];expected={};counter=0
    def add(label,updates=None,hard=None,warnings=None,duplicate_key=None):
        nonlocal counter
        counter+=1;row=dict(base[table]);keys=TABLE_SPECS[table]['keys']
        if table=='Targets':row['Month']=date(2021,(counter-1)%12+1,1)
        else:row[keys[0]]='K_'+label
        if duplicate_key is not None:
            if table=='Targets':row.update(Month=date(2022,1,1),StoreID=duplicate_key)
            else:row[keys[0]]=duplicate_key
        if table=='Returns':row['SalesID']='TX_'+label
        if updates:row.update(updates)
        row['_test_case']=label;cases.append(row);expected[label]={'hard':set(hard or []),'warnings':set(warnings or [])}
    first_key=TABLE_SPECS[table]['keys'][0]
    add('VALID')
    add('MISSING_KEY',{first_key:None},['KEY_NULL_'+first_key.upper()])
    blank_key='StoreID' if table=='Targets' else first_key
    add('BLANK_KEY',{blank_key:' \u00a0 '},['KEY_BLANK_'+blank_key.upper()])
    dup='S_SYN' if table=='Targets' else 'K_DUP'
    add('DUP_A',hard=['DUPLICATE_BUSINESS_KEY','KEY_NORMALIZATION_COLLISION'],duplicate_key=dup)
    add('DUP_B',hard=['DUPLICATE_BUSINESS_KEY','KEY_NORMALIZATION_COLLISION'],duplicate_key=' '+dup+' ')
    if TABLE_SPECS[table]['descriptions']:
        col=TABLE_SPECS[table]['descriptions'][0];add('OPTIONAL_BLANK',{col:'\u00a0'},warnings=['MISSING_'+col.upper()])
        add('UNICODE',{col:'  Zo\u00eb  \u674e  '})
    if TABLE_SPECS[table]['domains']:
        col=next(iter(TABLE_SPECS[table]['domains']));add('NEW_CATEGORY',{col:'NEW_DOMAIN_VALUE'},warnings=['UNEXPECTED_'+col.upper()])
    if TABLE_SPECS[table]['money']:
        col='ProfitTarget' if table=='Targets' else TABLE_SPECS[table]['money'][0]
        add('NEGATIVE_MONEY',{col:Decimal('-1')},warnings=['SIGNED_'+col.upper()+'_REVIEW'])
    if table=='Products':
        add('REQUIRED_PRICE',{'UnitPrice':None},['REQUIRED_UNITPRICE'])
        add('LOSS_LEADER',{'UnitCost':Decimal('25.000000')},warnings=['COST_ABOVE_PRICE'])
    elif table=='Stores':
        add('MISSING_OPENING',{'OpeningDate':None},warnings=['OPENING_DATE_MISSING'])
        add('FUTURE_OPENING',{'OpeningDate':date(2030,1,1)},warnings=['OPENING_DATE_FUTURE'])
    elif table=='Promotions':
        add('REVERSED_PERIOD',{'EndDate':date(2019,1,1)},['PROMOTION_DATE_ORDER'])
        add('BAD_PERCENT',{'DiscountPercent':101.0},['PERCENT_RANGE'])
        add('PERCENT_PRECISION',{'DiscountPercent':10.1234567},['CAST_LOSS_DISCOUNTPERCENT'])
        add('NONFINITE',{'DiscountPercent':float('nan')},['PERCENT_NONFINITE'])
    elif table=='Sales':
        add('NULL_PROMOTION',{'PromotionID':None})
        add('MISSING_PRODUCT',{'ProductID':'NO_PARENT'},['REFERENCE_MISSING_PRODUCTID'])
        add('MISSING_DATE',{'Date':None},['REQUIRED_DATE'])
        add('PROMO_PERIOD',{'Date':datetime(2020,2,1,tzinfo=timezone.utc)},warnings=['PROMOTION_PERIOD_MISMATCH'])
        add('PROMO_DISCOUNT',{'Discount':Decimal('0.200000')},warnings=['PROMOTION_DISCOUNT_MISMATCH'])
        add('BOTH_PROMO',{'Date':datetime(2020,2,1,tzinfo=timezone.utc),'Discount':Decimal('0.200000')},warnings=['PROMOTION_PERIOD_MISMATCH','PROMOTION_DISCOUNT_MISMATCH'])
        add('SIGNED_QUANTITY',{'Quantity':-1},warnings=['QUANTITY_ADJUSTMENT_REVIEW'])
    elif table=='Returns':
        add('MISSING_SALE',{'SalesID':'NO_PARENT'},['REFERENCE_MISSING_SALESID'])
        add('WRONG_CUSTOMER',{'CustomerID':'C_OTHER'},['RETURN_CUSTOMER_MISMATCH'])
        add('BEFORE_SALE',{'ReturnDate':date(2019,1,1)},['RETURN_BEFORE_SALE'])
        add('EXCESS_QUANTITY',{'ReturnQuantity':100},warnings=['CUMULATIVE_RETURN_EXCEEDS_SALE'])
        add('SIGNED_QUANTITY',{'ReturnQuantity':-1},warnings=['RETURN_QUANTITY_ADJUSTMENT_REVIEW'])
        # Unique sale per fixture prevents cumulative test cases contaminating unrelated cases.
        sales_rows=[]
        for row in cases:
            if row['SalesID']!='NO_PARENT':sales_rows.append(dict(base['Sales'],SalesID=row['SalesID']))
        refs['Sales']=data_frame('Sales',sales_rows,True)
    elif table=='Targets':
        add('BAD_MONTH',{'Month':date(2023,1,15)},['MONTH_GRAIN_INVALID'])
        add('NEGATIVE_CUSTOMERS',{'CustomerTarget':-1},['CUSTOMER_TARGET_NEGATIVE'])
        add('MISSING_STORE',{'StoreID':'NO_PARENT'},['REFERENCE_MISSING_STOREID'])
        add('FUTURE_PLAN',{'Month':date(2030,1,1)})
    fixture=data_frame(table,cases,test=True)
    checked,stats=classify(table,fixture,refs,asof,True)
    observed=checked.select('_test_case','_dq_error_codes','_dq_warning_codes',*TABLE_SPECS[table]['keys']).collect()
    if len(observed)!=len(cases):raise AssertionError('Synthetic join changed input multiplicity')
    failures=[]
    for row in observed:
        exp=expected[row['_test_case']];actual_errors=set(row['_dq_error_codes']);actual_warn=set(row['_dq_warning_codes'])
        if bool(actual_errors)!=bool(exp['hard']) or not exp['hard'].issubset(actual_errors) or not exp['warnings'].issubset(actual_warn):
            failures.append({'case':row['_test_case'],'expected_errors':sorted(exp['hard']),'actual_errors':sorted(actual_errors),
                'expected_warnings':sorted(exp['warnings']),'actual_warnings':sorted(actual_warn)})
    if failures:raise AssertionError('Synthetic rule assertions failed: '+json.dumps(failures))
    # Strong preservation assertions on the actual native Spark pipeline.
    valid=checked.filter(F.col('_test_case')=='VALID').first()
    for money in TABLE_SPECS[table]['money']:
        if valid[money]!=base[table][money]:raise AssertionError('Synthetic monetary value changed')
    if table=='Sales' and (valid['SalesAmount']!=Decimal('40') or valid['Discount']!=Decimal('0.1') or valid['Date'].microsecond!=123456):raise AssertionError('Recorded amount/discount/timestamp preservation failed')
    if TABLE_SPECS[table]['descriptions']:
        col=TABLE_SPECS[table]['descriptions'][0]
        uni=checked.filter(F.col('_test_case')=='UNICODE').first()
        if uni[col]!='Zo\u00eb  \u674e':raise AssertionError('Unicode/case/internal spaces not preserved')
        if checked.filter(F.col('_test_case')=='OPTIONAL_BLANK').first()[col] is not None:raise AssertionError('Optional blank not NULL')
    accepted=sum(not row['_dq_error_codes'] for row in observed);rejected=len(observed)-accepted
    if accepted+rejected!=len(cases):raise AssertionError('Synthetic count equation failed')
    return {'status':'PASS','fixture_input':len(cases),'fixture_accepted':accepted,'fixture_rejected':rejected,
            'test_cases':list(expected),'hard_assertions_and_warning_assertions':True,'preservation_assertions':True}
