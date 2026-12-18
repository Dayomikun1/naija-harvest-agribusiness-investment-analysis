// No third-party dependencies. Generate independent cash ledgers and Excel formula definitions.
const fs=require('fs'), assert=require('assert')
process.chdir(__dirname)
function read(file){
 const lines=fs.readFileSync(file,'utf8').replace(/^\uFEFF/,'').trim().split(/\r?\n/)
 const parse=l=>l.split(/,(?=(?:[^"]*"[^"]*")*[^"]*$)/).map(x=>x.replace(/^"|"$/g,''))
 const h=parse(lines.shift())
 return lines.filter(Boolean).map(l=>Object.fromEntries(parse(l).map((x,i)=>[h[i],x!==''&&isFinite(x)?+x:x])))
}
const annual=read('../../05_Three_Statement_Model/Integrated_Projection_2026_2030_All_Scenarios.csv')
const profile=read('../Phase_E_Annual_Funding_Profile.csv'), opening=read('../../04_Assumptions/Opening_2026_Hypothetical.csv').map(t=>t.NGN)
const reg=read('../../04_Assumptions/Phase_C_Register.csv'), hist=read('../../03_Historical_Financials/Monthly_Operating_Reconstruction_2024_2025.csv').slice(-12)
const cases=['Downside','Base','Upside'], sum=a=>a.reduce((x,y)=>x+y,0), max=Math.max,min=Math.min
const near=(a,b)=>assert(Math.abs(a-b)<.005,a+' vs '+b)
near(sum(hist.map(t=>t.NetRevenue_NGN)),110917757.01)
assert(annual.length===15&&profile.length===15&&hist.every((t,i)=>+t.Month.slice(5,7)===i+1&&t.Month.startsWith('2025')))
const sheets={}, detail=[],summary=[],coverage=[]
function page(n,title,note,headers){
 const a=sheets[n]=[[title],[note],headers.split('|')]
 return a
}
const dashboard=page('Decision','NAIJA HARVEST FOODS    /    Monthly funding test','SYNTHETIC   |   NGN millions   |   Floor pass tests timing only. A missed month fails the path. No funds committed.','Case|Test|First gap|Peak month|Peak gap m|First unpaid|Equity m|Draw m|Min DSCR|2030 DSCR|Cash gate|Credit gate|Peak unpaid m|First gap m')
const plans=page('Terms','01    /    Hypothetical offers and stresses','Blue = editable. Amounts in NGN. Start month 1 = Jan 2026. Columns C and D exclude separate Phase E schedules.','Test|Start month|Equity NGN|Loan NGN|DSO extra|Fixed cut|GM lift|APR|Fee|Grace mo|Term mo|DSCR test')
const ops=page('Annual','02    /    Operating anchors','Phase D and E snapshots   |   NGN   |   No new money in the original path. December controls apply to Unfunded only.','Case|Year|Revenue|COGS|Fixed|Variable|Launch|Capex|Interest|Principal|Pretax|Floor|DSO|DIO|DPO|Tax rate|E tranche|D cash|E gap|D CFO')
const time=page('Timing','03    /    Payment conventions','Synthetic 2025 sales weights repeated as a timing proxy. Cash floor comes from Annual. Use whole months and positive weights.','Month|2025 sales|Weight|Assumption|Value')
const cover=page('Service','04    /    Calendar-year coverage','NGN   |   Cash available excludes capital raised. Fees enter liquidity separately. Coverage uses all scheduled principal and interest.','Case|Test|Year|CFADS|Old service|New service|Total due|DSCR|Threshold|Gate|End loan|Cash bridge|Gap bridge|CFO bridge')
const tests=[
 ['Unfunded'],['E upfront'],['E staged Jan'],['E staged Dec'],['Equity 40',1,40],['Half equity',1,20],['Late equity',4,40],
 ['Slow receipts',1,40,0,15],['Fixed relief',1,40,0,0,.1],['Margin lift',1,40,0,0,0,.03],
 ['Combined',1,40,0,15,.1,.03],['Debt 40',1,0,40],['Debt delayed',4,0,40],['Improved only',1,0,0,0,.1,.03],
 ['Equity 50',1,50],['Debt 50',1,0,50]]
const timing=[['Opening cash',opening[0]],['Opening AR',opening[1]],['Opening stock',opening[2]],['Opening AP',opening[5]],['Opening loan',opening[6]+opening[7]],['Reset months',3],['Launch months',3],['Capex month',6],['Principal month',12],['Tax month',12]]
hist.forEach((h,i)=>time.push([i+1,h.NetRevenue_NGN,'=B'+(4+i)+'/SUM(B4:B15)',...(timing[i]||[])]))
const date=i=>(2026+Math.floor(i/12))+'-'+String(i%12+1).padStart(2,'0')
tests.forEach(([name,start=1,eq=0,debt=0,slow=0,cut=0,lift=0])=>plans.push([name,start,eq*1e6,debt*1e6,slow,cut,lift,.18,.02,12,48,1.25]))
const header='Test|Period|Sales|COGS|End AR|End stock|End AP|Receipts|Suppliers|Fixed|Variable|Launch|Tax|Capex|CFADS|Old interest|Old principal|Old balance|Equity|Loan draw|Fee|New interest|New principal|Loan end|Service|Open cash|Open unpaid|Total due|Paid|Cash end|Unpaid|Floor|Floor gap|Net position|Check|Flag|Index|Loan age|Cash bridge'
for(const [ci,name] of cases.entries()){
 const tab=page(name,name.toUpperCase()+'    /    Monthly cash ledger','NGN   |   Filter by test. Cash is floored at zero. Unpaid amounts block continuation. All subsequent entries are conditional.',''+header)
 const years=annual.filter(t=>t.Scenario===name)
 const driver=(k,y)=>reg.find(v=>v.Input===k&&['Shared',name].includes(v.Scenario))[y]
 const anchors=years.map((v,i)=>{
  const y=2026+i, e=profile.find(t=>t.Year===y&&t.Scenario===name)
  assert(v.Year===y)
  near(v.ClosingCash_NGN,e.UnfundedClosingCash_NGN)
  near(v.LiquidityShortfall_NGN,e.UnfundedGap_NGN)
  const row=[name,y,...['Revenue','COGS','FixedExpenses','VariableExpenses','Implementation','Capex','Interest','Principal','Pretax','MinimumCashFloor'].map(k=>v[k+'_NGN']),driver('DSO',y),driver('DIO',y),driver('DPO',y),driver('Tax',y)/100,e.HypotheticalNewEquityAtYearEnd_NGN,v.ClosingCash_NGN,e.UnfundedGap_NGN,v.CFO_NGN]
  ops.push(row)
  return row
 })
 for(const [ti,test] of tests.entries()){
  const tr=ti+4, [id,start,eq,loan,slow,cut,lift,apr,fee,grace,term,threshold]=plans[ti+3]
  const first=tab.length+1, serviceStart=cover.length+1
  const rows=[],dscr=[]
  let cash=opening[0],ar=opening[1],inv=opening[2],ap=opening[5],old=opening[6]+opening[7],bal=0,unpaid=0,bridge=cash
  for(let i=0;i<60;i++){
   const y=Math.floor(i/12),m=i%12+1,w=hist[m-1].NetRevenue_NGN/110917757.01
   const [,year,s,c,f,v,l,k,oi,op,pt,floor,dso,dio,dpo,tax,stage]=anchors[y]
   const cost=c-lift*s, den=max(1,4-m)
   const endAR=ar+(s*(dso+slow)/365-ar)/den,endInv=inv+(cost*dio/365-inv)/den,endAP=ap+(cost*dpo/365-ap)/den
   const receipts=s*w+ar-endAR,supplier=cost*w+endInv-inv+ap-endAP
   const fixed=f*(1-cut)/12,variable=v*w,launch=m<=3?l/3:0,taxes=m===12?max(0,pt+lift*s+f*cut)*tax:0,cap=m===6?k:0
   const cf=receipts-supplier-fixed-variable-launch-taxes-cap
   const age=i+2-start,draw=age===1?loan:0,issue=ti===1&&i===0?sum(anchors.map(a=>a[16])):ti===2&&m===1||ti===3&&m===12?stage:age===1?eq:0
   const interest=(bal+draw)*apr/12,principal=age>grace?min(bal,loan/(term-grace)):0
   const oldp=m===12?op:0,service=oi/12+oldp+interest+principal
   const due=unpaid+receipts-cf+service+fee*draw,resources=cash+receipts+issue+draw,paid=min(due,resources)
   const end=max(0,resources-paid),arrears=max(0,due-paid),gap=max(0,floor+arrears-end)
   old-=oldp;bal+=draw-principal;bridge+=cf+issue+draw-service-fee*draw
   near(bridge,end-arrears);near(gap,max(0,floor-bridge))
   assert(min(receipts,supplier,paid,end,arrears,old,bal,interest,principal)>=-0.00001&&end*arrears===0)
   const row=[id,date(i),s*w,cost*w,endAR,endInv,endAP,receipts,supplier,fixed,variable,launch,taxes,cap,cf,oi/12,oldp,old,issue,draw,draw*fee,interest,principal,bal,service,cash,unpaid,due,paid,end,arrears,floor,gap,end-arrears,0,gap>.005?'FAIL':'OK',i+1,age,bridge]
   rows.push(row);detail.push([name,...row])
   cash=end;unpaid=arrears;ar=endAR;inv=endInv;ap=endAP
   const r=tab.length+1,p=r-1,a=4+ci*5+y,t=m+3
   const prev=(col,init)=>i?col+p:init
   const fixedRef=col=>'Terms!'+col+tr, an=col=>'Annual!'+col+a
   const denF='MAX(1,Timing!E9+1-Timing!A'+t+')'
   const target=(col,init,str)=>prev(col,init)+'+('+str+'/365-'+prev(col,init)+')/'+denF
   const equity=ti===1?'IF(AK#=1,SUM(Annual!Q'+(a-y)+':Q'+(a-y+4)+'),0)':ti===2||ti===3?'IF(~A='+(ti===2?1:12)+',@Q,0)':'IF(AL#=1,$C,0)'
   const formulas=['@C*~C','(@D-@C*$G)*~C',target('E','Timing!E5','@C*(@M+$E)'),target('F','Timing!E6','(@D-@C*$G)*@N'),target('G','Timing!E7','(@D-@C*$G)*@O'),
   'C#+'+prev('E','Timing!E5')+'-E#','D#+F#-'+prev('F','Timing!E6')+'+'+prev('G','Timing!E7')+'-G#',
   '@E*(1-$F)/12','@F*~C','IF(~A<=Timing!E10,@G/Timing!E10,0)','IF(~A=Timing!E13,MAX(0,@K+@C*$G+@E*$F)*@P,0)','IF(~A=Timing!E11,@H,0)','H#-SUM(I#:N#)','@I/12','IF(~A=Timing!E12,@J,0)',prev('R','Timing!E8')+'-Q#',equity,'IF(AL#=1,$D,0)','T#*$I','('+prev('X','0')+'+T#)*$H/12','IF(AND(AL#>$J,AL#<=$K),MIN('+prev('X','0')+',$D/($K-$J)),0)',prev('X','0')+'+T#-W#','P#+Q#+V#+W#',prev('AD','Timing!E4'),prev('AE','0'),'AA#+SUM(I#:N#)+Y#+U#','MIN(AB#,Z#+H#+S#+T#)','MAX(0,Z#+H#+S#+T#-AC#)','MAX(0,AB#-AC#)','@L','MAX(0,AF#-AH#)','AD#-AE#','MAX(ABS(AM#-AH#),ABS(X#+'+'SUM(W'+first+':W#)-SUM(T'+first+':T#)),ABS(R#+SUM(Q'+first+':Q#)-Timing!E8),-MIN(H#,I#,R#,X#,AD#,AE#))','IF(OR(AI#>0.01,AG#>0.005),"FAIL","OK")',String(i+1),'AK#-$B+1',prev('AM','Timing!E4')+'+O#+S#+T#-Y#-U#']
   tab.push([id,date(i),...formulas.map(f=>'='+f.replaceAll('#',r).replace(/@(\w)/g,(_,k)=>an(k)).replace(/\$(\w)/g,(_,k)=>fixedRef(k)).replace(/~(\w)/g,(_,k)=>'Timing!'+k+t))])

   if(m===12){
    const yr=rows.slice(-12),total=j=>sum(yr.map(q=>q[j]))
    const available=total(14), legacy=total(15)+total(16),fresh=total(21)+total(22),ratio=available/(legacy+fresh)
    dscr.push(ratio)
    if(!ti){
     near(bridge,anchors[y][17]);near(gap,anchors[y][18]);near(available+k-oi,anchors[y][19])
     near(ar,years[y].AccountsReceivable_NGN);near(inv,years[y].Inventory_NGN);near(ap,years[y].AccountsPayable_NGN)
    }
    near(total(2),s);near(total(3),cost);near(total(9),f*(1-cut));near(total(13),k)
    const cr=cover.length+1,tot=k=>'SUM('+name+'!'+k+(r-11)+':'+k+r+')'
    cover.push([name,id,year,'='+tot('O'),'='+tot('P')+'+'+tot('Q'),'='+tot('V')+'+'+tot('W'),'=E'+cr+'+F'+cr,'=IF(G'+cr+'>0,D'+cr+'/G'+cr+',0)','=Terms!L'+tr,'=IF(H'+cr+'>=I'+cr+',"PASS","FAIL")','='+name+'!X'+r,...ti?['-','-','-']:['='+name+'!AH'+r+'-'+an('R'),'='+name+'!AG'+r+'-'+an('S'),'='+tot('O')+'+'+tot('N')+'-'+tot('P')+'-'+an('T')]])
    coverage.push([name,id,year,available,legacy,fresh,legacy+fresh,ratio,threshold,ratio>=threshold?'PASS':'FAIL',bal])
   }
  }
  const last=tab.length,range=k=>name+'!'+k+first+':'+k+last
  const peak=max(...rows.map(z=>z[32])),firstGap=rows.find(q=>q[32]>.005),peakRow=rows.find(q=>q[32]===peak),firstDue=rows.find(q=>q[30]>.005)
  const amount=j=>sum(rows.map(q=>q[j]))
  near(old,0);near(bal,0);near(amount(19),loan);near(amount(22),loan)
  near(amount(18),[1,2,3].includes(ti)?max(...anchors.map(q=>q[18])):eq)
  if(loan)near(amount(21),loan*apr/12*(grace+(term-grace+1)/2))
  const result=[name,id,firstGap?.[1]||'None',firstGap?peakRow[1]:'None',peak,firstDue?.[1]||'None',amount(18),amount(19),min(...dscr),dscr[4],firstGap?'FAIL':'PASS',min(...dscr)>=threshold?'PASS':'FAIL',max(...rows.map(q=>q[30])),firstGap?.[32]||0,amount(21),amount(20),rows.at(-1)[33]]
  summary.push(result)
  const dr=dashboard.length+1,match=k=>'IFERROR(INDEX('+range('B')+',MATCH("FAIL",'+range('AJ')+',0)),"None")'
  dashboard.push([name,id,'='+match(),'=IF(E'+dr+'<0.000000005,"None",INDEX('+range('B')+',MATCH(MAX('+range('AG')+'),'+range('AG')+',0)))','=MAX('+range('AG')+')/1E6','=IFERROR(INDEX('+range('B')+',MATCH(TRUE,INDEX('+range('AE')+'>0.005,0),0)),"None")','=SUM('+range('S')+')/1E6','=SUM('+range('T')+')/1E6','=MIN(Service!H'+serviceStart+':H'+cover.length+')','=Service!H'+cover.length,'=IF(C'+dr+'="None","PASS","FAIL")','=IF(I'+dr+'>=Terms!L'+tr+',"PASS","FAIL")','=MAX('+range('AE')+')/1E6','=IFERROR(INDEX('+range('AG')+',MATCH("FAIL",'+range('AJ')+',0))/1E6,0)'])
 }
 const block=summary.slice(-tests.length)
 assert(block[0][10]==='FAIL'&&block[11][11]==='FAIL'&&block[6][2]===block[0][2])
 assert(block[7][4]>block[4][4]&&block[8][4]<=block[4][4]&&block[9][4]<=block[4][4])
}
function csv(file,header,data){
 fs.writeFileSync(file+'.csv',[header.split('|'),...data].map(row=>row.map(v=>typeof v==='number'?v.toFixed(8):v).join(',')).join('\r\n')+'\r\n')
}
csv('Monthly','Case|'+header,detail)
csv('Funding','Case|Test|FirstGap|PeakMonth|PeakGap|FirstUnpaid|Equity|Draw|MinDSCR|FinalDSCR|CashGate|CreditGate|PeakUnpaid|FirstGapAmount|NewInterest|Fee|EndNet',summary)
csv('Debt_Service','Case|Test|Year|CFADS|OldService|NewService|TotalService|DSCR|Threshold|Gate|EndLoan',coverage)
if(process.argv.includes('--excel'))console.log(JSON.stringify(sheets))
else console.log('PASS',detail.length,'monthly bridges,',coverage.length,'annual schedules,',summary.length,'paths, 15 Phase D/E ties and stress tests')
