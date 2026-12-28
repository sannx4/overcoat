import {useEffect,useRef} from 'react';
import * as echarts from 'echarts/core';
import {LineChart} from 'echarts/charts';
import {GridComponent,TooltipComponent} from 'echarts/components';
import {CanvasRenderer} from 'echarts/renderers';
echarts.use([LineChart,GridComponent,TooltipComponent,CanvasRenderer]);
export default function TraceChart({samples}){
  const host=useRef(null),chart=useRef(null);
  useEffect(()=>{const c=echarts.init(host.current,null,{renderer:'canvas'});chart.current=c;const ro=new ResizeObserver(()=>c.resize());ro.observe(host.current);return()=>{ro.disconnect();c.dispose();chart.current=null;};},[]);
  useEffect(()=>{chart.current?.setOption({animation:false,backgroundColor:'transparent',grid:{left:42,right:16,top:20,bottom:34},tooltip:{trigger:'axis',backgroundColor:'#1b211c',borderColor:'#5c624f',textStyle:{color:'#eee9d9'},formatter:(items)=>items.length?items[0].value[0]+' ms · '+items[0].value[1]+' px':''},xAxis:{type:'value',min:0,max:samples.length?undefined:500,name:'ms',nameTextStyle:{color:'#b0b5a8'},axisLabel:{color:'#b0b5a8'},axisLine:{lineStyle:{color:'#50574c'}},splitLine:{show:false}},yAxis:{type:'value',min:0,max:samples.length?undefined:100,name:'px',nameTextStyle:{color:'#b0b5a8'},axisLabel:{color:'#b0b5a8'},splitLine:{lineStyle:{color:'#313a30',type:'dashed'}}},series:[{type:'line',showSymbol:samples.length===1,symbolSize:6,lineStyle:{color:'#d5ae70',width:2.5},itemStyle:{color:'#d5ae70'},areaStyle:{color:'rgba(213,174,112,0.12)'},data:samples.map(s=>[Math.round(s.ms),Math.round(s.distance*10)/10])}]},true);},[samples]);
  return <div ref={host} className="trace-chart" role="img" aria-label={samples.length?'Line chart showing displacement from the starting point by time':'Empty gesture displacement chart'}/>;
}
