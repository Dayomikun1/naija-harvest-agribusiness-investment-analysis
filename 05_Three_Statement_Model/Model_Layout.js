// Build sheet definitions only. Excel calculates every output.
const {reg,hist}=JSON.parse(require('fs').readFileSync(0,'utf8').replace(/^\uFEFF/,''))
const cases=['Downside','Base','Upside'], cols=[...'BCDEF'], years=[2026,2027,2028,2029,2030]
const sheets={}, map=[5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,22,23,24,25,26,30,31,32,33,34,35,36,37,38,39,44,47,50,45,51,54,55,56,59,60,61,62,63,64]
function sheet(name,title,note){
 const a=sheets[name]={rows:[[title],[note]],bands:[],bold:[],inputs:[],pct:[],red:[],gap:[]}
 a.put=(r,...v)=>a.rows[r-1]=v
 a.band=(r,t,...v)=>{a.bands.push(r);a.put(r,t,...v)}
 return a
}
const dash=sheet('Dashboard','NAIJA HARVEST FOODS    /    Liquidity & performance','SYNTHETIC   |   Nominal NGN millions   |   Negative cash is unfunded. Later recovery cannot cure an earlier breach.')
const h=sheet('Historical','01    /    Reconciled operating history','Phase B   |   Synthetic NGN   |   Green figures are source inputs. Estimated operating result excludes unknown items.')
h.band(4,'Operating history',2024,2025)
;['NetRevenue','EstimatedCOGS','EstimatedGrossProfit','FixedOperatingExpenses','VariableOperatingExpenses','TotalOperatingExpenses','EstimatedOperatingProfit','OtherIncome','Depreciation','Interest','IncomeTax','NetIncome','OperatingCashFlow'].forEach((k,i)=>h.put(i+5,k.replace(/([a-z])([A-Z])/g,'$1 $2'),...hist.map((v,j)=>{
 const c=cols[j]
 return ({2:'='+c+'5-'+c+'6',5:'='+c+'8+'+c+'9',6:'='+c+'7-'+c+'10'})[i]??(i>6?'Unknown':+v[k+'_NGN'])
})))
h.bold=[7,10,11]
const o=sheet('Opening','02    /    Hypothetical opening position','1 JAN 2026   |   Shared by all cases   |   Blue cells are draft assumptions. Implied equity is an opening residual only.')
o.band(4,'Opening assumptions','Value','Unit','Basis')
reg.slice(0,8).forEach((v,i)=>o.put(5+i,v.Input,+v.Value,v.Unit,v.Rationale))
o.inputs=['B5:B10','B12']
o.band(14,'Pro forma schedule','NGN')
;['Cash','Receivables','Inventory','Net PPE','Total assets','Trade payables','Current debt','Long-term debt','Total liabilities','Implied equity','Operating NWC','Balance difference'].forEach((v,i)=>o.put(15+i,v,'='+['B5','ROUND(Historical!C5*B6/365,2)','ROUND(Historical!C6*B7/365,2)','B9','SUM(B15:B18)','ROUND(Historical!C6*B8/365,2)','MIN(B10,Drivers!B'+(reg.findIndex(t=>t.Input==='Principal')-3)+')','B10-B21','SUM(B20:B22)','B19-B23','B16+B17-B20','B19-B20-B21-B22-B24'][i]))
o.bold=[19,23,24,26]
const d=sheet('Drivers','03    /    Annual assumptions','DRAFT   |   Low confidence   |   Blue = editable. Enter rates as Excel percentages. Shared changes affect all three cases.')
d.band(4,'Case / input',...years,'Unit','Model effect','Assumption basis')
const keys={}
reg.slice(8).forEach((v,i)=>{
 const n=i+5
 keys[v.Scenario+v.Input]=n
 d.put(n,v.Scenario+'  /  '+v.Input,...years.map(y=>+v[y]/(v.Unit==='%'?100:1)),v.Unit,v.Effect,v.Rationale)
 if(v.Unit==='%')d.pct.push(n)
 if(!['LossRelief','OtherFlows','ResidualValue'].includes(v.Input))d.inputs.push('B'+n+':F'+n)
})
cases.forEach(name=>{
 const s=sheet(name,name.toUpperCase()+'    /    Integrated statements','HYPOTHETICAL   |   Nominal NGN   |   Expenses and principal shown positive. Red cells flag unresolved liquidity risks.')
 for(const [r,t] of [[4,'01    Income statement'],[21,'02    Working capital'],[28,'03    Cash flows'],[41,'04    Balance sheet'],[53,'05    Liquidity'],[58,'06    Reconciliation   /   NGN']])s.band(r,t,...years)
 const labels={5:'Volume index|Price index|Unit cost index|Net revenue|Cost of goods sold|Gross profit|Fixed costs|Variable costs|Implementation|Depreciation|Illustrative EBIT|Cash interest|Pretax profit|Cash tax|Net income|Gross margin',22:'Receivables|Inventory|Payables|Operating NWC|Increase in NWC',29:'Net income plus depreciation|Operating cash flow|Capital expenditure|Investing cash flow|New borrowing|Principal paid|Equity issued|Distributions|Financing cash flow|Opening cash|Closing cash|Net movement',42:'Cash / unfunded deficit|Receivables + inventory|Net plant and equipment|Total assets|Trade payables|Total debt|Due within one year|Long-term portion|Closing equity|Liabilities and equity|Total liabilities',54:'Minimum liquidity|Pre-funding cash|Closing shortfall|Pre-funding shortfall',59:'Balance sheet|Cash bridge|PPE roll-forward|Debt roll-forward|Equity roll-forward|CFO vs direct method|Accounting checks|Debt service|Schedule checks|Liquidity status|Interest difference|NWC movement difference'}
 for(const [r,str] of Object.entries(labels))str.split('|').forEach((t,i)=>s.put(+r+i,t))
 s.bold=[8,10,15,19,25,30,32,37,39,45,51,56,65,68];s.red=['B39:F39','B42:F42','B55:F55'];s.gap=['B56:F57'];s.pct=[20]
 cols.forEach((c,i)=>{
 const p=cols[i-1],prev=(r,b)=>p?p+r:b, A=prev(22,'Opening!B16'),I=prev(23,'Opening!B17'),P=prev(24,'Opening!B20'),D=prev(47,'Opening!B10'),E=prev(50,'Opening!B24'),F=prev(44,'Opening!B18')
 const key=k=>keys[name+k]||keys['Shared'+k]||(()=>{throw Error(k)})()
 const dep=['IF(Opening!B12>='+ (i+1)+',Opening!B18/Opening!B12,0)',...cols.slice(0,i).map((v,j)=>'IF(Drivers!'+v+key('Life')+'>='+(i-j)+','+v+'31/Drivers!'+v+key('Life')+',0)')].join('+')
 const formulas={
 5:prev(5,1)+'*(1+@Volume)',6:prev(6,1)+'*(1+@Price)',7:prev(7,1)+'*(1+(1-@ImportShare)*@Inflation+@ImportShare*((1+@FX)*(1+@USDInflation)-1))*(1-@Efficiency)',
 8:'Historical!C5*#5*#6',9:'Historical!C6*#5*#7',10:'#8-#9',11:prev(11,'Historical!C8')+'*(1+@FixedGrowth)',12:'#8*@VariableRatio',13:'@Implementation',14:dep,15:'#10-SUM(#11:#14)',16:D+'*@Rate',17:'#15-#16',18:'MAX(0,#17)*@Tax',19:'#17-#18',20:'IF(#8=0,0,#10/#8)',
 22:'#8*@DSO/365',23:'#9*@DIO/365',24:'#9*@DPO/365',25:'#22+#23-#24',26:'#25-'+prev(25,'Opening!B25'),
 29:'#19+#14',30:'#29-#26',31:'@Maintenance+@Expansion',32:'-#31',33:'@Draw',34:'@Principal',35:'@Injection',36:'@Distribution',37:'#33+#35-#34-#36',38:prev(39,'Opening!B15'),39:'#38+#40',40:'#30+#32+#37',
 42:'#39',43:'#22+#23',44:F+'+#31-#14',45:'SUM(#42:#44)',46:'#24',47:D+'+#33-#34',48:i<4?'MIN(#47,'+cols[i+1]+'34)':'MAX(0,#47)',49:'#47-#48',50:E+'+#19+#35-#36',51:'#52+#50',52:'#46+#48+#49',
 54:'@Floor',55:'#38+#30+#32-#34-#36',56:'MAX(0,#54-#39)',57:'MAX(0,#54-#55)',
 59:'#45-#51',60:'#42-#38-#30-#32-#37',61:'#44-'+F+'+#14+#32',62:'#48+#49-'+D+'-@Draw+@Principal',63:'#50-'+E+'-#19-@Injection+@Distribution',
 64:'#30-(#8-#22+'+A+'-#9-#23+'+I+'+#24-'+P+'-SUM(#11:#13)-#16-#18)',
 65:'IF(MAX(MAX(#59:#64),-MIN(#59:#64),ABS(#69),ABS(#70))<=0.01,"PASS","FAIL")',
 66:'IF(AND(#16+#34>0,#16+#34>#30+#16),"AT RISK","OK")',
 67:'IF(OR(#34>'+D+',MIN(#44,#47,#34,#31,#33,#35,#36)<0,@Life<1,Opening!B12<1,Opening!B11<>0,@ResidualValue<>0,@OtherFlows<>0,@LossRelief<>0,#14>'+F+'+0.01'+(i===4?',#47<>0':'')+'),"FAIL","OK")',
 68:'IF(#39<0,"DEFICIT",IF(#56>0,"BELOW FLOOR","OK"))',69:'#16-(#47-#33+#34)*@Rate',70:'#26-(#22-'+A+'+#23-'+I+'-#24+'+P+')'}
 for(const [r,f] of Object.entries(formulas))s.rows[r-1].push('='+f.replaceAll('#',c).replace(/@(\w+)/g,(_,k)=>'Drivers!'+c+key(k)))
 })
})

dash.band(4,'Funding risk','First breach','Initial gap','Peak gap','2030 cash','Checks')
cases.forEach((n,i)=>{
 const first=cols.reduceRight((acc,c,j)=>'IF('+n+'!'+c+'56>0,'+years[j]+','+acc+')','"None"')
 dash.put(i+5,n,'='+first,'=IF(ISNUMBER(B'+(5+i)+'),INDEX('+n+'!B56:F56,1,B'+(5+i)+'-2025)/1000000,0)','=MAX('+n+'!B56:F56)/1000000','='+n+'!F39/1000000','=IF(COUNTIF('+n+'!B65:F65,"PASS")+COUNTIF('+n+'!B67:F67,"OK")=10,"PASS","FAIL")')
})
for(const [r,t,k] of [[9,'Closing cash',39],[14,'Gap to minimum cash',56],[19,'Net income',19],[24,'Operating cash flow',30],[29,'Revenue',8]]){
 dash.band(r,t,...years)
 cases.forEach((n,i)=>dash.put(r+1+i,n,...cols.map(c=>'='+n+'!'+c+k+'/1000000')))
}
dash.red=['E5:E7','B10:F12'];dash.gap=['C5:D7','B15:F17']
dash.band(51,'Reading the model')
;['01   Edit blue cells on Opening and Drivers. Historical is the synthetic operating reconstruction. All amounts outside this page are NGN.',
'02   Each case links income, working capital, cash flow and balance sheet. See rows 59-70 for checks and debt service.',
'03   PASS covers arithmetic and schedule rules only. Red gaps are hypothetical deficits relative to the cash floor, never automatic loans.',
'04   Use whole years for useful lives. Grey exclusions stay at zero. No assumed dividends, rescue funding or expansion in the draft.',
'05   Annual periods omit seasonal stress. The first breach is measured after explicit funding. See each case for pre-funding gaps.',
'06   Sources: Phase B historical CSV and Phase C register. Draft assumptions are low confidence. No valuation or investment advice.'].forEach((t,i)=>dash.put(i+52,t))
console.log(JSON.stringify({sheets,map,keys}))
