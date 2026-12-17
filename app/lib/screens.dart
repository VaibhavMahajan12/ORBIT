import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'api.dart';

String d(DateTime x)=>DateFormat('yyyy-MM-dd').format(x);
String hm(TimeOfDay t)=>'${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';
TimeOfDay parseTime(String s){final p=s.split(':');return TimeOfDay(hour:int.parse(p[0]),minute:int.parse(p[1]));}
void msg(BuildContext c,Object e)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Exception: ',''))));

class HomeScreen extends StatefulWidget {final VoidCallback onTheme;const HomeScreen({super.key,required this.onTheme});@override State<HomeScreen> createState()=>_HomeScreenState();}
class _HomeScreenState extends State<HomeScreen>{
 int tab=0; DateTime month=DateTime(DateTime.now().year,DateTime.now().month,1); DateTime selectedDate=DateTime.now(); bool loading=false; List<dynamic> activities=[],sleep=[],historyActivities=[]; Map<String,dynamic> analytics={};
 @override void initState(){super.initState();load();}
 Future<void> load() async {setState(()=>loading=true);try{
  final start=DateTime(month.year,month.month,1),end=DateTime(month.year,month.month+1,0);
  final historyStart=DateTime(month.year-10,month.month,month.day);
  final results=await Future.wait([Api.request('GET','/activities',query:{'start':d(start),'end':d(end)}),Api.request('GET','/sleep',query:{'start':d(start),'end':d(end)}),Api.request('GET','/analytics',query:{'month':'${month.month}','year':'${month.year}'}),Api.request('GET','/activities',query:{'start':d(historyStart),'end':d(end)})]);
  activities=results[0];sleep=results[1];analytics=results[2];historyActivities=results[3];
 }catch(e){if(mounted)msg(context,e);}finally{if(mounted)setState(()=>loading=false);}}
 Future<void> createActivity() async {final result=await showDialog<bool>(context:context,builder:(_)=>ActivityDialog());if(result==true)load();}
 Future<void> addSleep() async {final result=await showDialog<bool>(context:context,builder:(_)=>SleepDialog());if(result==true)load();}
 Future<void> status(dynamic a,String s) async {try{await Api.request('PATCH','/activities/${a['id']}',body:{'status':s});load();}catch(e){msg(context,e);}}
 @override Widget build(BuildContext c){
  final pages=[dashboard(),schedule(),sleepPage(),analyticsPage()];
  final wide=MediaQuery.of(c).size.width>=900;
  return Scaffold(
   body: Row(children:[
    if(wide) _sidebar(),
    Expanded(child:Column(children:[
     if(!wide) AppBar(title:const Text('ORBIT  •  YOUR LIFE. IN SYNC.'),actions:[IconButton(onPressed:widget.onTheme,icon:const Icon(Icons.contrast))]),
     Expanded(child:loading?const Center(child:CircularProgressIndicator()):SafeArea(child:pages[tab])),
    ])),
   ]),
   bottomNavigationBar:wide?null:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.dashboard_outlined),label:'Overview'),NavigationDestination(icon:Icon(Icons.calendar_month),label:'Schedule'),NavigationDestination(icon:Icon(Icons.nights_stay_outlined),label:'Sleep'),NavigationDestination(icon:Icon(Icons.insights),label:'Analytics')]),
   floatingActionButton:tab==1?FloatingActionButton.extended(onPressed:createActivity,label:const Text('Add activity'),icon:const Icon(Icons.add)):tab==2?FloatingActionButton.extended(onPressed:addSleep,label:const Text('Log sleep'),icon:const Icon(Icons.add)):null
  );
 }
 Widget _sidebar()=>Container(width:260,decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface, border:Border(right:BorderSide(color:Theme.of(context).dividerColor))),padding:const EdgeInsets.fromLTRB(20,30,20,22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Row(children:[Container(width:46,height:46,decoration:BoxDecoration(color:Theme.of(context).colorScheme.primary,borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.radio_button_checked,color:Colors.white)),const SizedBox(width:12),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('ORBIT',style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800,letterSpacing:1.4)),Text('YOUR LIFE. IN SYNC.',style:TextStyle(fontSize:10,letterSpacing:1.2,color:Theme.of(context).hintColor))])]),
  const SizedBox(height:38),Text('WORKSPACE',style:TextStyle(fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1.6,color:Theme.of(context).hintColor)),const SizedBox(height:12),
  _navItem(0,Icons.grid_view,'Overview'),_navItem(1,Icons.calendar_today_outlined,'My Schedule'),_navItem(2,Icons.nightlight_outlined,'Sleep Tracker'),_navItem(3,Icons.insights,'Analytics'),_navItem(4,Icons.auto_awesome,'AI Life Coach'),
  const Spacer(),Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff6258f5),Color(0xff8275ff)]),borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Small steps. Real progress.',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('Your consistency is built one intentional day at a time.',style:TextStyle(color:Colors.white70)),const SizedBox(height:12),OutlinedButton(onPressed:()=>setState(()=>tab=3),style:OutlinedButton.styleFrom(foregroundColor:Colors.white,side:const BorderSide(color:Colors.white54)),child:const Text('View my progress ↗'))]))
 ]));
 Widget _navItem(int index,IconData icon,String label){final selected=tab==index;return Padding(padding:const EdgeInsets.only(bottom:7),child:ListTile(selected:selected,selectedTileColor:Theme.of(context).colorScheme.primary.withOpacity(.13),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)),leading:Icon(icon,color:selected?Theme.of(context).colorScheme.primary:null),title:Text(label,style:TextStyle(fontWeight:selected?FontWeight.w700:FontWeight.w500,color:selected?Theme.of(context).colorScheme.primary:null)),onTap:()=>index<4?setState(()=>tab=index):msg(context,'AI Life Coach is coming soon.')));}
 Widget dashboard(){final today=d(DateTime.now());final todays=activities.where((a)=>a['activity_date']==today).toList();final done=todays.where((a)=>a['status']=='done').length;return ListView(padding:const EdgeInsets.all(20),children:[
  Text(DateFormat('EEEE, d MMMM').format(DateTime.now()),style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:8),Text('Make today count.',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:20),
  Wrap(spacing:12,runSpacing:12,children:[metric('Today completed','$done / ${todays.length}',Icons.check_circle),metric('Monthly completion','${analytics['completion_rate']??0}%',Icons.trending_up),metric('Average sleep','${((analytics['average_sleep_minutes']??0)/60).toStringAsFixed(1)} hrs',Icons.bedtime)]),
  const SizedBox(height:22),section('Today’s schedule',todays.isEmpty?'Nothing scheduled for today. Add activities in Schedule.':''),
  ...todays.map(activityCard)
 ]);}
 Widget schedule(){final selected=selectedDate;final date=d(selected);final todays=activities.where((a)=>a['activity_date']==date).toList();return ListView(padding:const EdgeInsets.fromLTRB(32,28,32,100),children:[
  Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(DateFormat('EEEE, MMMM d').format(selected).toUpperCase(),style:TextStyle(fontSize:12,letterSpacing:1.5,fontWeight:FontWeight.bold,color:Theme.of(context).hintColor)),const SizedBox(height:10),Text('Make time for what matters.',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold))]),OutlinedButton.icon(onPressed:widget.onTheme,icon:const Icon(Icons.contrast),label:const Text('Theme'))]),
  const SizedBox(height:28),Wrap(spacing:12,runSpacing:12,children:[SizedBox(width:205,child:OutlinedButton.icon(onPressed:()async{final v=await showDatePicker(context:context,initialDate:selected,firstDate:DateTime(2020),lastDate:DateTime(2100));if(v!=null){setState((){selectedDate=v;month=DateTime(v.year,v.month,1);});await load();}},icon:const Icon(Icons.calendar_today),label:Text(DateFormat('dd-MM-yyyy').format(selected)),style:OutlinedButton.styleFrom(padding:const EdgeInsets.all(18)))),SizedBox(width:170,child:DropdownButtonFormField<String>(value:'Day view',decoration:const InputDecoration(border:OutlineInputBorder()),items:const [DropdownMenuItem(value:'Day view',child:Text('Day view')),DropdownMenuItem(value:'Month view',child:Text('Month view'))],onChanged:(v){if(v=='Month view')setState(()=>month=DateTime(selected.year,selected.month,1));}))]),
  const SizedBox(height:20),Card(child:Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(DateFormat('MMM d, yyyy').format(selected),style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),Text('Plan it. Show up. Check it off.',style:TextStyle(color:Theme.of(context).hintColor)),const SizedBox(height:24),if(todays.isEmpty)const Padding(padding:EdgeInsets.symmetric(vertical:28),child:Center(child:Text('No activities in this period. Add one to get started.'))) else ...[
  if(MediaQuery.of(context).size.width>700)Row(children:['ACTIVITY','DATE & TIME','CATEGORY','PRIORITY','STATUS','UPDATE'].map((x)=>Expanded(child:Text(x,style:TextStyle(fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1,color:Theme.of(context).hintColor)))).toList()),const Divider(height:24),...todays.map((a)=>_scheduleRow(a))
 ]]))),
 ]);}
 Widget _scheduleRow(dynamic a)=>Padding(padding:const EdgeInsets.symmetric(vertical:10),child:MediaQuery.of(context).size.width>700?Row(children:[Expanded(child:Text(a['title'],style:const TextStyle(fontWeight:FontWeight.w700))),Expanded(child:Text('${a['activity_date']}  •  ${a['start_time'].toString().substring(0,5)} – ${a['end_time'].toString().substring(0,5)}')),Expanded(child:Text('${a['category']}')),Expanded(child:Text('${a['priority']}')),Expanded(child:Wrap(spacing:4,children:['done','not_done','skipped','pending'].map((v)=>ChoiceChip(label:Text(v=='not_done'?'Not done':v[0].toUpperCase()+v.substring(1)),selected:a['status']==v,onSelected:(_)=>status(a,v))).toList())),PopupMenuButton<String>(onSelected:(v)async{if(v=='delete'){await Api.request('DELETE','/activities/${a['id']}');load();}else if(v=='series'){await Api.request('DELETE','/activities/${a['id']}',query:{'series':'true'});load();}else if(v=='edit'){final ok=await showDialog<bool>(context:context,builder:(_)=>ActivityDialog(existing:a));if(ok==true)load();}},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete this date')),PopupMenuItem(value:'series',child:Text('Delete entire series'))])]):activityCard(a));
 Widget activityCard(dynamic a)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Row(children:[Expanded(child:Text(a['title'],style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),PopupMenuButton<String>(onSelected:(v)async{if(v=='delete'){await Api.request('DELETE','/activities/${a['id']}');load();}else if(v=='series'){await Api.request('DELETE','/activities/${a['id']}',query:{'series':'true'});load();}else if(v=='edit'){final ok=await showDialog<bool>(context:context,builder:(_)=>ActivityDialog(existing:a));if(ok==true)load();}},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete this date')),PopupMenuItem(value:'series',child:Text('Delete entire series'))])]),
  Text('${a['activity_date']}  •  ${a['start_time'].toString().substring(0,5)} – ${a['end_time'].toString().substring(0,5)}  •  ${a['category']}'),
  const SizedBox(height:8),Wrap(spacing:6,children:['done','not_done','skipped','pending'].map((s)=>ChoiceChip(label:Text(s=='not_done'?'Not done':s[0].toUpperCase()+s.substring(1)),selected:a['status']==s,onSelected:(_)=>status(a,s))).toList())
 ])));
 Widget sleepPage() {
  final durations = sleep.map<int>((r) => (r['duration_minutes'] as num).round()).toList();
  final avg = durations.isEmpty ? 0 : durations.reduce((a, b) => a + b) ~/ durations.length;
  final best = durations.isEmpty ? 0 : durations.reduce((a, b) => a > b ? a : b);
  final target = durations.isEmpty ? 0 : durations.where((m) => m >= 480).length * 100 ~/ durations.length;
  String hours(int m) => '${m ~/ 60}h ${(m % 60).toString().padLeft(2, '0')}m';

  return ListView(padding: const EdgeInsets.fromLTRB(32, 28, 32, 100), children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(DateFormat('EEEE, MMMM d').format(DateTime.now()).toUpperCase(), style: TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold, color: Theme.of(context).hintColor)),
        const SizedBox(height: 10),
        Text('Rest is part of progress.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
      ]),
      FilledButton.icon(onPressed: addSleep, icon: const Icon(Icons.add), label: const Text('Log sleep')),
    ]),
    const SizedBox(height: 24),
    Text('Sleep journal', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
    Text('Manually record your bedtime and wake-up time.', style: TextStyle(color: Theme.of(context).hintColor)),
    const SizedBox(height: 18),
    LayoutBuilder(builder: (c, box) {
      final cols = box.maxWidth > 1000 ? 4 : (box.maxWidth > 600 ? 2 : 1);
      final w = (box.maxWidth - 12.0 * (cols - 1)) / cols;
      return Wrap(spacing: 12, runSpacing: 12, children: [
        _sleepMetric('Monthly average', hours(avg), Icons.nightlight_round, 'Across recorded nights', w),
        _sleepMetric('Target achieved', '$target%', Icons.check_circle_outline, 'Recorded nights meeting target', w),
        _sleepMetric('Best sleep', hours(best), Icons.auto_awesome, 'Longest logged duration', w),
        _sleepMetric('Nights recorded', '${sleep.length}', Icons.receipt_long, 'This month', w),
      ]);
    }),
    const SizedBox(height: 22),
    Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Sleep duration trend', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      Text('Hours slept each night. A steadier line means more consistent duration, not a medical assessment of sleep cycles.', style: TextStyle(color: Theme.of(context).hintColor)),
      const SizedBox(height: 20),
      SizedBox(height: 220, child: durations.isEmpty
        ? const Center(child: Text('No sleep records yet'))
        : LineChart(LineChartData(
            minY: 0,
            maxY: (durations.reduce((a, b) => a > b ? a : b) / 60 + 1).clamp(10, 24).toDouble(),
            gridData: const FlGridData(show: true),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 48, getTitlesWidget: (v, m) => Text('${v.toInt()}h'))),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) => Text('${v.toInt() + 1}', style: const TextStyle(fontSize: 10)))),
            ),
            lineBarsData: [LineChartBarData(isCurved: true, barWidth: 3, dotData: const FlDotData(show: true), spots: durations.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value / 60)).toList())],
          )),
      ),
    ]))),
    const SizedBox(height: 20),
    Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Sleep history', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      Text('Your personal sleep record', style: TextStyle(color: Theme.of(context).hintColor)),
      const SizedBox(height: 12),
      if (sleep.isEmpty) const Text('No sleep records this month')
      else ...sleep.map((r) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.bedtime_outlined),
        title: Text(hours((r['duration_minutes'] as num).toInt()), style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${r['sleep_date']}  •  ${DateFormat('h:mm a').format(DateTime.parse(r['bedtime']).toLocal())} – ${DateFormat('h:mm a').format(DateTime.parse(r['wake_time']).toLocal())}  •  Quality ${r['quality']}/10'),
        trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { await Api.request('DELETE', '/sleep/${r['id']}'); load(); }),
      )),
    ]))),
  ]);
 }
 Widget _sleepMetric(String title, String value, IconData icon, String note, double width) => SizedBox(
  width: width,
  child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Align(alignment: Alignment.centerRight, child: Icon(icon, color: Theme.of(context).colorScheme.primary)),
    const SizedBox(height: 8), Text(title, style: TextStyle(color: Theme.of(context).hintColor)),
    const SizedBox(height: 12), Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
    Text(note, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
  ]))),
 );
 Widget analyticsPage() {
  final rate = ((analytics['completion_rate'] ?? 0) as num).toDouble();
  final days = DateUtils.getDaysInMonth(month.year, month.month);
  final average = (analytics['average_sleep_minutes'] ?? 0) as num;
  final targetNights = sleep.where((r) => ((r['duration_minutes'] ?? 0) as num) >= 480).length;
  final targetRate = sleep.isEmpty ? 0 : targetNights * 100 ~/ sleep.length;
  final titles = <String>[];
  final titleMap = <String, String>{};
  for (final a in activities) {
    final raw = (a['title'] ?? 'Untitled activity').toString().trim();
    final key = raw.toLowerCase();
    if (!titleMap.containsKey(key)) { titleMap[key] = raw; titles.add(raw); }
  }
  titles.sort((a,b) => a.toLowerCase().compareTo(b.toLowerCase()));
  final selectedTitle = titles.isEmpty ? null : (titles.contains(_stabilityTitle) ? _stabilityTitle : titles.first);
  if (selectedTitle != null && selectedTitle != _stabilityTitle) _stabilityTitle = selectedTitle;
  final decided = historyActivities.where((a) => ['done','not_done','skipped'].contains(a['status'])).toList();
  final recent = decided.where((a) => DateTime.parse(a['activity_date']).isAfter(DateTime.now().subtract(const Duration(days:30)))).toList();
  final consistency = recent.isEmpty ? 0.0 : recent.where((a) => a['status']=='done').length * 100.0 / recent.length;
  final currentStreak = _currentActivityStreak(historyActivities);
  final bestStreak = _bestActivityStreak(historyActivities);
  final activityCounts = <String, int>{};
  final activityDone = <String, int>{};
  for (final a in activities) {
    final name = (a['title'] ?? 'Untitled activity').toString().trim();
    activityCounts[name] = (activityCounts[name] ?? 0) + 1;
    if (a['status'] == 'done') activityDone[name] = (activityDone[name] ?? 0) + 1;
  }
  final totalDone = activities.where((a) => a['status']=='done').length;
  final totalDecided = activities.where((a) => ['done','not_done','skipped'].contains(a['status'])).length;
  final missed = activities.where((a) => a['status']=='not_done').length;
  final futureCount = activities.where((a) => a['status']=='pending').length;

  return ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 100), children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(DateFormat('EEEE, MMMM d').format(DateTime.now()).toUpperCase(), style: TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold, color: Theme.of(context).hintColor)),
        const SizedBox(height: 8),
        Text('See your progress clearly.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
      ]),
      Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
        DropdownButton<int>(value: month.month, items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(DateFormat('MMMM').format(DateTime(2020, i + 1))))), onChanged: (v) { if (v != null) { setState(() => month = DateTime(month.year, v, 1)); load(); } }),
        DropdownButton<int>(value: month.year, items: List.generate(7, (i) { final y=DateTime.now().year-3+i; return DropdownMenuItem(value:y,child:Text('$y')); }), onChanged:(v){if(v!=null){setState(()=>month=DateTime(v,month.month,1));load();}}),
        OutlinedButton.icon(onPressed: () => msg(context, 'Report export is coming soon.'), icon: const Icon(Icons.download), label: const Text('Export report')),
      ]),
    ]),
    const SizedBox(height: 18),
    LayoutBuilder(builder: (c,b) {
      final cols=b.maxWidth>1050?3:(b.maxWidth>650?2:1); final w=(b.maxWidth-12.0*(cols-1))/cols;
      return Wrap(spacing:12,runSpacing:12,children:[
        _sleepMetric('Current streak','$currentStreak days',Icons.local_fire_department,'Consecutive fully completed days',w),
        _sleepMetric('Best ever','$bestStreak days',Icons.emoji_events,'Longest completed-day streak',w),
        _sleepMetric('Consistency (30 days)','${consistency.toStringAsFixed(0)}%',Icons.trending_up,'Completed of decided activity instances',w),
        _sleepMetric('Activities tracked','${activities.length}',Icons.calendar_month,'Scheduled occurrences this month',w),
        _sleepMetric('Missed activities','$missed',Icons.event_busy,'Marked as not done this month',w),
        _sleepMetric('Pending activities','$futureCount',Icons.pending_actions,'Still awaiting a check-in',w),
      ]);
    }),
    const SizedBox(height:18),
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('${DateFormat('MMMM yyyy').format(month)} activity calendar',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),
      Text('Every activity you add appears here automatically. Green = completed · Yellow = missed · Grey = skipped · Muted = pending.',style:TextStyle(fontSize:12,color:Theme.of(context).hintColor)),
      const SizedBox(height:14),
      if(titles.isEmpty) const Padding(padding:EdgeInsets.all(28),child:Center(child:Text('No activities scheduled this month. Add activities in My Schedule to see your analytics.')))
      else SingleChildScrollView(scrollDirection: Axis.horizontal,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[SizedBox(width:190,child:Text('ACTIVITY',style:TextStyle(fontSize:11,fontWeight:FontWeight.bold,color:Theme.of(context).hintColor))),...List.generate(days,(i)=>SizedBox(width:31,child:Center(child:Text('${i+1}',style:TextStyle(fontSize:10,fontWeight:FontWeight.w600,color:Theme.of(context).hintColor))))),const SizedBox(width:12),const SizedBox(width:54,child:Text('TOTAL',style:TextStyle(fontSize:11,fontWeight:FontWeight.bold)))]),
        const SizedBox(height:5),
        ...titles.map((title){
          final group=activities.where((a)=>(a['title']??'').toString().trim().toLowerCase()==title.toLowerCase()).toList();
          final done=group.where((a)=>a['status']=='done').length;
          return Padding(padding:const EdgeInsets.symmetric(vertical:3),child:Row(children:[
            SizedBox(width:190,child:Tooltip(message:'${group.length} scheduled occurrences',child:Text(title,overflow:TextOverflow.ellipsis,style:TextStyle(fontWeight:FontWeight.w700,color:Theme.of(context).colorScheme.primary)))),
            ...List.generate(days,(i){
              final date=d(DateTime(month.year,month.month,i+1)); final items=group.where((a)=>a['activity_date']==date).toList();
              Color bg=Colors.transparent; Widget child=const SizedBox.shrink();
              if(items.isNotEmpty){
                final statuses=items.map((a)=>(a['status']??'pending').toString()).toSet();
                if(statuses.length==1 && statuses.first=='done'){bg=const Color(0xff65cf88);child=const Icon(Icons.check,color:Colors.white,size:16);}
                else if(statuses.contains('not_done')){bg=const Color(0xffffcf55);child=const Icon(Icons.close,color:Colors.white,size:15);}
                else if(statuses.length==1 && statuses.first=='skipped'){bg=const Color(0xff858b96);child=const Icon(Icons.do_not_disturb_on_outlined,color:Colors.white,size:15);}
                else {bg=Theme.of(context).colorScheme.surfaceContainerHighest;child=const Icon(Icons.more_horiz,size:14);}
              }
              return Tooltip(message:items.isEmpty?'No activity':items.map((a)=>'${a['status']}').join(', '),child:Container(width:29,height:29,margin:const EdgeInsets.symmetric(horizontal:1),decoration:BoxDecoration(color:bg,border:Border.all(color:Theme.of(context).dividerColor.withOpacity(.45)),borderRadius:BorderRadius.circular(3)),child:Center(child:child)));
            }),
            const SizedBox(width:12),SizedBox(width:54,child:Text('$done/${group.length}',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:Theme.of(context).colorScheme.primary))),
          ]));
        }),
      ])),
      const SizedBox(height:12),Wrap(spacing:14,runSpacing:8,children:[_legend(const Color(0xff65cf88),'Completed'),_legend(const Color(0xffffcf55),'Missed'),_legend(const Color(0xff858b96),'Skipped'),_legend(Theme.of(context).colorScheme.surfaceContainerHighest,'Pending / no check-in')]),
    ]))),
    const SizedBox(height:18),
    LayoutBuilder(builder:(c,b){
      final stacked=b.maxWidth<850;
      final performance=Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Activity goal performance',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),
        Text('Completion rate for each activity you created',style:TextStyle(color:Theme.of(context).hintColor,fontSize:12)),const SizedBox(height:18),
        if(titles.isEmpty)const Text('Your activity performance will appear here.') else ...titles.map((name){final total=activityCounts[name]??0;final complete=activityDone[name]??0;final pct=total==0?0.0:complete/total;return Padding(padding:const EdgeInsets.only(bottom:14),child:Column(children:[Row(children:[Expanded(child:Text(name,overflow:TextOverflow.ellipsis)),Text('${(pct*100).toStringAsFixed(0)}% · $complete/$total')]),const SizedBox(height:6),LinearProgressIndicator(value:pct,minHeight:8,borderRadius:BorderRadius.circular(8))]));}),
      ])));
      final stability=Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Text('Activity stability',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold))),if(titles.isNotEmpty)DropdownButton<String>(value:selectedTitle,items:titles.map((x)=>DropdownMenuItem(value:x,child:Text(x,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){if(v!=null)setState(()=>_stabilityTitle=v);})]),
        Text('Weekly completion pattern over the last 12 weeks',style:TextStyle(color:Theme.of(context).hintColor,fontSize:12)),const SizedBox(height:18),
        if(selectedTitle==null)const Text('Add an activity to see its consistency.') else _activityStabilityChart(selectedTitle),
      ])));
      return stacked?Column(children:[performance,stability]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:performance),const SizedBox(width:14),Expanded(child:stability)]);
    }),
    const SizedBox(height:18),
    LayoutBuilder(builder:(c,b){final stacked=b.maxWidth<700;final recovery=Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Monthly recovery snapshot',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),Text('Sleep target achievement from your manual logs',style:TextStyle(color:Theme.of(context).hintColor,fontSize:12)),const SizedBox(height:16),Row(children:[SizedBox(width:100,height:100,child:PieChart(PieChartData(centerSpaceRadius:30,sections:[PieChartSectionData(value:targetNights.toDouble(),color:Colors.green,radius:14,showTitle:false),PieChartSectionData(value:(sleep.length-targetNights).toDouble(),color:Theme.of(context).colorScheme.surfaceContainerHighest,radius:14,showTitle:false)]))),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('$targetRate%',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold)),Text('${(average/60).toStringAsFixed(1)}h average sleep'),Text('${sleep.length} nights',style:TextStyle(color:Theme.of(context).hintColor))]))])])));
      final insights=Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('What the numbers say',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),Text('Automatic observations from your actual activity check-ins',style:TextStyle(color:Theme.of(context).hintColor,fontSize:12)),const SizedBox(height:12),_insight('You completed $totalDone of ${activities.length} scheduled activity instances this month (${activities.isEmpty?0:(totalDone*100/activities.length).round()}%).'),_insight('$missed activities were marked missed, while $futureCount are still pending.'),if(titles.isNotEmpty)_insight('Most completed activity: ${titles.reduce((a,b)=>(activityDone[a]??0)>(activityDone[b]??0)?a:b)}.'),_insight('Your average manually recorded sleep was ${(average/60).toStringAsFixed(1)}h. Sleep duration is based on your manual logs.')])));
      return stacked?Column(children:[recovery,insights]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:recovery),const SizedBox(width:14),Expanded(child:insights)]);
    }),
  ]);
 }
 String? _stabilityTitle;
 int _currentActivityStreak(List<dynamic> rows){
  final byDay=<String,List<dynamic>>{};for(final a in rows){byDay.putIfAbsent(a['activity_date'].toString(),()=>[]).add(a);}
  var cursor=DateTime.now();int streak=0;
  for(var i=0;i<370;i++){final key=d(cursor);final items=byDay[key];if(items==null||items.isEmpty){if(i==0){cursor=cursor.subtract(const Duration(days:1));continue;}break;}if(items.every((a)=>a['status']=='done')){streak++;cursor=cursor.subtract(const Duration(days:1));}else break;}
  return streak;
 }
 int _bestActivityStreak(List<dynamic> rows){
  final byDay=<String,List<dynamic>>{};for(final a in rows){byDay.putIfAbsent(a['activity_date'].toString(),()=>[]).add(a);}
  final dates=byDay.keys.toList()..sort();int best=0,run=0;DateTime? previous;
  for(final key in dates){final date=DateTime.parse(key);final complete=byDay[key]!.every((a)=>a['status']=='done');if(complete){run=previous!=null&&date.difference(previous!).inDays==1?run+1:1;if(run>best)best=run;}else{run=0;}previous=date;}
  return best;
 }
 Widget _legend(Color color,String label)=>Row(mainAxisSize:MainAxisSize.min,children:[Container(width:12,height:12,decoration:BoxDecoration(color:color,border:Border.all(color:Theme.of(context).dividerColor),borderRadius:BorderRadius.circular(3))),const SizedBox(width:5),Text(label,style:TextStyle(fontSize:11,color:Theme.of(context).hintColor))]);
 Widget _activityStabilityChart(String title){
  final now=DateTime.now();final spots=<FlSpot>[];final labels=<String>[];
  for(var week=11;week>=0;week--){final end=DateTime(now.year,now.month,now.day).subtract(Duration(days:week*7));final start=end.subtract(const Duration(days:6));final rows=historyActivities.where((a){final dt=DateTime.parse(a['activity_date']);return (a['title']??'').toString().trim().toLowerCase()==title.toLowerCase()&&!dt.isBefore(start)&&!dt.isAfter(end);}).toList();final decided=rows.where((a)=>['done','not_done','skipped'].contains(a['status'])).toList();final pct=decided.isEmpty?0.0:decided.where((a)=>a['status']=='done').length*100.0/decided.length;spots.add(FlSpot((11-week).toDouble(),pct));labels.add(DateFormat('d/M').format(start));}
  final values=spots.where((s)=>s.y>0).map((s)=>s.y).toList();final avg=values.isEmpty?0.0:values.reduce((a,b)=>a+b)/values.length;final stability=avg>=75?'High':avg>=45?'Moderate':'Needs work';
  return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[SizedBox(height:150,child:LineChart(LineChartData(minY:0,maxY:100,gridData:FlGridData(show:true),borderData:FlBorderData(show:false),titlesData:FlTitlesData(leftTitles:AxisTitles(sideTitles:SideTitles(showTitles:true,reservedSize:34,getTitlesWidget:(v,m)=>Text('${v.toInt()}%',style:const TextStyle(fontSize:9)))),bottomTitles:AxisTitles(sideTitles:SideTitles(showTitles:true,interval:3,getTitlesWidget:(v,m){final i=v.toInt();return i>=0&&i<labels.length?Padding(padding:const EdgeInsets.only(top:6),child:Text(labels[i],style:const TextStyle(fontSize:9))):const SizedBox.shrink();})),topTitles:const AxisTitles(sideTitles:SideTitles(showTitles:false)),rightTitles:const AxisTitles(sideTitles:SideTitles(showTitles:false))),lineBarsData:[LineChartBarData(spots:spots,isCurved:true,barWidth:3,dotData:FlDotData(show:false),belowBarData:BarAreaData(show:true,color:Theme.of(context).colorScheme.primary.withOpacity(.12))) ]))),const SizedBox(height:10),Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:Colors.green.withOpacity(.15),borderRadius:BorderRadius.circular(8)),child:Text('$stability stability',style:const TextStyle(fontWeight:FontWeight.bold))),const SizedBox(width:10),Expanded(child:Text('Average completion: ${avg.toStringAsFixed(0)}% · based on decided check-ins',style:TextStyle(fontSize:11,color:Theme.of(context).hintColor)))])]);
 }
 Widget _insight(String text)=>Container(width:double.infinity,margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(border:Border.all(color:Theme.of(context).dividerColor),borderRadius:BorderRadius.circular(10)),child:Row(children:[Icon(Icons.auto_awesome,size:15,color:Theme.of(context).colorScheme.primary),const SizedBox(width:10),Expanded(child:Text(text,style:const TextStyle(fontSize:12)))]));
 Widget metric(String title,String value,IconData icon)=>SizedBox(width:MediaQuery.of(context).size.width>700?220:155,child:Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Theme.of(context).colorScheme.primary),const SizedBox(height:10),Text(value,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),Text(title)]))));
 Widget section(String title,String subtitle)=>Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:Theme.of(context).textTheme.titleLarge),if(subtitle.isNotEmpty)Text(subtitle)]));
}

class ActivityDialog extends StatefulWidget {final dynamic existing;const ActivityDialog({super.key,this.existing});@override State<ActivityDialog> createState()=>_ActivityDialogState();}
class _ActivityDialogState extends State<ActivityDialog>{
 final title=TextEditingController(),notes=TextEditingController();String category='Study',priority='Medium';DateTime day=DateTime.now(),until=DateTime.now();TimeOfDay start=const TimeOfDay(hour:9,minute:0),end=const TimeOfDay(hour:10,minute:0);bool repeat=false,busy=false;
 @override void initState(){super.initState();final a=widget.existing;if(a!=null){title.text=a['title'];notes.text=a['notes']??'';category=a['category'];priority=a['priority'];day=DateTime.parse(a['activity_date']);start=parseTime(a['start_time']);end=parseTime(a['end_time']);until=day;}}
 Future<void> pickDate(bool last)async{final v=await showDatePicker(context:context,initialDate:last?until:day,firstDate:DateTime(2020),lastDate:DateTime(2100));if(v!=null)setState((){if(last)until=v;else day=v;});}
 Future<void> pickTime(bool isStart)async{final v=await showTimePicker(context:context,initialTime:isStart?start:end,builder:(c,child)=>MediaQuery(data:MediaQuery.of(c).copyWith(alwaysUse24HourFormat:false),child:child!));if(v!=null)setState((){if(isStart)start=v;else end=v;});}
 Future<void> save()async{if(title.text.trim().isEmpty)return;setState(()=>busy=true);try{if(widget.existing==null){await Api.request('POST','/activities',body:{'title':title.text.trim(),'category':category,'activity_date':d(day),'start_time':hm(start),'end_time':hm(end),'priority':priority,'notes':notes.text,'repeat_until':d(repeat?until:day)});}else{await Api.request('PATCH','/activities/${widget.existing['id']}',body:{'title':title.text.trim(),'category':category,'activity_date':d(day),'start_time':hm(start),'end_time':hm(end),'priority':priority,'notes':notes.text});}if(mounted)Navigator.pop(context,true);}catch(e){if(mounted)msg(context,e);}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext c)=>AlertDialog(title:Text(widget.existing==null?'Add activity':'Edit activity'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
  TextField(controller:title,decoration:const InputDecoration(labelText:'Activity name')),DropdownButtonFormField(value:category,decoration:const InputDecoration(labelText:'Category'),items:['Study','Work','Health','Personal','Other'].map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setState(()=>category=v!)),
  ListTile(title:const Text('Date'),subtitle:Text(DateFormat('dd MMM yyyy').format(day)),trailing:const Icon(Icons.calendar_month),onTap:()=>pickDate(false)),
  ListTile(title:const Text('Start time'),subtitle:Text(start.format(c)),trailing:const Icon(Icons.access_time),onTap:()=>pickTime(true)),
  ListTile(title:const Text('End time'),subtitle:Text(end.format(c)),trailing:const Icon(Icons.access_time),onTap:()=>pickTime(false)),
  DropdownButtonFormField(value:priority,decoration:const InputDecoration(labelText:'Priority'),items:['Low','Medium','High'].map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setState(()=>priority=v!)),
  if(widget.existing==null)CheckboxListTile(value:repeat,onChanged:(v)=>setState(()=>repeat=v??false),title:const Text('Repeat every day')),
  if(repeat&&widget.existing==null)ListTile(title:const Text('Repeat until'),subtitle:Text(DateFormat('dd MMM yyyy').format(until)),onTap:()=>pickDate(true)),
  TextField(controller:notes,decoration:const InputDecoration(labelText:'Notes (optional)'))
 ])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:busy?null:save,child:Text(busy?'Saving':'Save'))]);
}
class SleepDialog extends StatefulWidget{const SleepDialog({super.key});@override State<SleepDialog> createState()=>_SleepDialogState();}
class _SleepDialogState extends State<SleepDialog>{
 DateTime day=DateTime.now();TimeOfDay bed=const TimeOfDay(hour:22,minute:30),wake=const TimeOfDay(hour:7,minute:0);int quality=7;final notes=TextEditingController();
 Future<void> pick(bool b)async{final v=await showTimePicker(context:context,initialTime:b?bed:wake,builder:(c,child)=>MediaQuery(data:MediaQuery.of(c).copyWith(alwaysUse24HourFormat:false),child:child!));if(v!=null)setState(()=>b?bed=v:wake=v);}
 Future<void> save()async{var bd=DateTime(day.year,day.month,day.day,bed.hour,bed.minute);var wk=DateTime(day.year,day.month,day.day,wake.hour,wake.minute);if(!wk.isAfter(bd))wk=wk.add(const Duration(days:1));try{await Api.request('POST','/sleep',body:{'sleep_date':d(day),'bedtime':bd.toIso8601String(),'wake_time':wk.toIso8601String(),'quality':quality,'notes':notes.text});if(mounted)Navigator.pop(context,true);}catch(e){if(mounted)msg(context,e);}}
 @override Widget build(BuildContext c)=>AlertDialog(title:const Text('Log sleep'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
  ListTile(title:const Text('Sleep date'),subtitle:Text(d(day)),onTap:()async{final v=await showDatePicker(context:c,initialDate:day,firstDate:DateTime(2020),lastDate:DateTime(2100));if(v!=null)setState(()=>day=v);}),
  ListTile(title:const Text('Bedtime'),subtitle:Text(bed.format(c)),onTap:()=>pick(true)),ListTile(title:const Text('Wake-up time'),subtitle:Text(wake.format(c)),onTap:()=>pick(false)),
  Text('Sleep quality: $quality / 10'),Slider(value:quality.toDouble(),min:1,max:10,divisions:9,onChanged:(v)=>setState(()=>quality=v.round())),TextField(controller:notes,decoration:const InputDecoration(labelText:'Notes'))
 ])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:save,child:const Text('Save'))]);
}
