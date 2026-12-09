import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main()=>runApp(const App());
const blue=Color(0xFF4263EB),ink=Color(0xFF18253B),muted=Color(0xFF758198),canvas=Color(0xFFF5F6FA);
enum Priority{low,normal,high}
enum Filter{all,active,done}
class Task{
 Task({required this.id,required this.title,this.note='',this.done=false,this.priority=Priority.normal});
 String id,title,note;bool done;Priority priority;
 Map<String,dynamic> toMap()=>{'id':id,'title':title,'note':note,'done':done,'priority':priority.name};
 factory Task.fromMap(Map<String,dynamic> m)=>Task(id:m['id'],title:m['title'],note:m['note']??'',done:m['done']??false,priority:Priority.values.firstWhere((p)=>p.name==m['priority'],orElse:()=>Priority.normal));
}
class App extends StatelessWidget{const App({super.key});@override Widget build(BuildContext c)=>MaterialApp(title:'Daymark Tasks',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:blue,primary:blue),scaffoldBackgroundColor:canvas),home:const Home());}
class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_HomeState();}
class _HomeState extends State<Home>{
 final tasks=<Task>[]; Filter filter=Filter.all;String query='';bool loading=true;static const storage='daymark.tasks.v1';
 @override void initState(){super.initState();load();}
 Future<void> load()async{try{final p=await SharedPreferences.getInstance();final v=p.getString(storage);if(v!=null)tasks.addAll((jsonDecode(v) as List).map((x)=>Task.fromMap(Map<String,dynamic>.from(x))));}catch(_){}if(mounted)setState(()=>loading=false);}
 Future<void> save()async{final p=await SharedPreferences.getInstance();await p.setString(storage,jsonEncode(tasks.map((t)=>t.toMap()).toList()));}
 int get active=>tasks.where((t)=>!t.done).length;
 List<Task> get visible=>tasks.where((t){final f=filter==Filter.all||(filter==Filter.active&&!t.done)||(filter==Filter.done&&t.done);final q=query.toLowerCase().trim();return f&&(q.isEmpty||t.title.toLowerCase().contains(q)||t.note.toLowerCase().contains(q));}).toList();
 Future<void> edit([Task? old])async{final result=await showModalBottomSheet<Task>(context:context,isScrollControlled:true,builder:(_)=>Editor(task:old));if(result==null)return;setState((){final i=tasks.indexWhere((t)=>t.id==result.id);if(i<0)tasks.add(result);else tasks[i]=result;});await save();}
 Future<void> toggle(Task t)async{setState(()=>t.done=!t.done);await save();}
 Future<void> delete(Task t)async{setState(()=>tasks.remove(t));await save();if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Deleted: '+t.title),action:SnackBarAction(label:'Undo',onPressed:(){setState(()=>tasks.add(t));save();})));}
 @override Widget build(BuildContext c){final w=MediaQuery.sizeOf(c).width;return Scaffold(floatingActionButton:FloatingActionButton.extended(onPressed:()=>edit(),backgroundColor:ink,foregroundColor:Colors.white,icon:const Icon(Icons.add),label:const Text('New task')),body:SafeArea(child:Center(child:SizedBox(width:w>1000?850:w,child:ListView(padding:EdgeInsets.fromLTRB(w<600?22:42,26,w<600?22:42,110),children:[
 const Row(children:[Icon(Icons.checklist_rounded,color:blue,size:30),SizedBox(width:10),Text('DAYMARK',style:TextStyle(color:ink,fontWeight:FontWeight.w800,letterSpacing:1.6))]),
 const SizedBox(height:35),Text(greeting(),style:const TextStyle(color:muted)),const SizedBox(height:6),Text('Make room for what matters.',style:TextStyle(color:ink,fontSize:w<600?25:32,fontWeight:FontWeight.w700)),const SizedBox(height:8),Text(active==0?'You are all caught up.':'You have '+active.toString()+' tasks to focus on today.',style:const TextStyle(color:muted)),
 const SizedBox(height:22),Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:ink,borderRadius:BorderRadius.circular(18)),child:Column(children:[Row(children:[const Expanded(child:Text('Daily progress',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w600))),Text((tasks.length-active).toString()+' / '+tasks.length.toString()+' complete',style:const TextStyle(color:Colors.white70))]),const SizedBox(height:14),LinearProgressIndicator(value:tasks.isEmpty?0:(tasks.length-active)/tasks.length,minHeight:7,backgroundColor:Colors.white24,color:const Color(0xFF87A1FF))])),
 const SizedBox(height:25),Row(children:[const Text('Your tasks',style:TextStyle(color:ink,fontSize:19,fontWeight:FontWeight.w700)),const Spacer(),Text(tasks.length.toString()+' total',style:const TextStyle(color:muted))]),const SizedBox(height:12),
 TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(hintText:'Search tasks',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none))),
 const SizedBox(height:12),Wrap(spacing:8,children:Filter.values.map((f)=>ChoiceChip(label:Text(f.name=='active'?'To do':f.name=='done'?'Done':'All'),selected:filter==f,onSelected:(_)=>setState(()=>filter=f),showCheckmark:false,selectedColor:ink,labelStyle:TextStyle(color:filter==f?Colors.white:muted))).toList()),
 const SizedBox(height:12),if(loading)const Center(child:CircularProgressIndicator())else if(visible.isEmpty)Center(child:Padding(padding:const EdgeInsets.all(35),child:Column(children:[const Icon(Icons.task_alt,color:blue,size:38),const SizedBox(height:10),Text(tasks.isEmpty?'A clear start':'No matching tasks',style:const TextStyle(color:ink,fontWeight:FontWeight.w700)),Text(tasks.isEmpty?'Add a task and take it one step at a time.':'Try another search or filter.',style:const TextStyle(color:muted))])))else ...visible.map((t)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Card(color:Colors.white,elevation:0,child:ListTile(leading:IconButton(tooltip:'Toggle completion',onPressed:()=>toggle(t),icon:Icon(t.done?Icons.check_circle:Icons.circle_outlined,color:t.done?Colors.green:muted)),title:Text(t.title,style:TextStyle(decoration:t.done?TextDecoration.lineThrough:null,color:t.done?muted:ink,fontWeight:FontWeight.w600)),subtitle:t.note.isEmpty?null:Text(t.note,maxLines:1,overflow:TextOverflow.ellipsis),trailing:PopupMenuButton<String>(onSelected:(v)=>v=='edit'?edit(t):delete(t),itemBuilder:(_)=>const[PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))]))))),
 const SizedBox(height:20),const Center(child:Text('Your tasks stay on this device.',style:TextStyle(color:muted,fontSize:12)))
]))))));
 }
 String greeting(){final h=DateTime.now().hour;return h<12?'Good morning':h<17?'Good afternoon':'Good evening';}
}
class Editor extends StatefulWidget{const Editor({super.key,this.task});final Task? task;@override State<Editor> createState()=>_EditorState();}
class _EditorState extends State<Editor>{final form=GlobalKey<FormState>();late final title=TextEditingController(text:widget.task?.title??'');late final note=TextEditingController(text:widget.task?.note??'');late Priority priority=widget.task?.priority??Priority.normal;
 @override void dispose(){title.dispose();note.dispose();super.dispose();}
 void submit(){if(!form.currentState!.validate())return;final old=widget.task;Navigator.pop(context,Task(id:old?.id??DateTime.now().microsecondsSinceEpoch.toString(),title:title.text.trim(),note:note.text.trim(),done:old?.done??false,priority:priority));}
 @override Widget build(BuildContext c)=>Padding(padding:EdgeInsets.only(bottom:MediaQuery.viewInsetsOf(c).bottom),child:Form(key:form,child:Padding(padding:const EdgeInsets.fromLTRB(22,24,22,32),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.task==null?'Add a task':'Edit task',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w700)),const SizedBox(height:15),TextFormField(controller:title,autofocus:true,maxLength:100,decoration:const InputDecoration(labelText:'Task name',hintText:'What needs to get done?'),validator:(v)=>v==null||v.trim().isEmpty?'Add a task name.':null),TextFormField(controller:note,maxLines:2,maxLength:240,decoration:const InputDecoration(labelText:'Details (optional)')),const SizedBox(height:8),const Text('Priority'),Wrap(spacing:8,children:Priority.values.map((p)=>ChoiceChip(label:Text(p.name),selected:priority==p,onSelected:(_)=>setState(()=>priority=p))).toList()),const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton(onPressed:submit,child:Text(widget.task==null?'Add task':'Save changes')))]))));
}

