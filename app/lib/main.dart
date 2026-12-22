import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Set this to the HTTPS URL of your deployed API before building.
const apiBaseUrl = 'https://xyz-r0h0.onrender.com';
void main() => runApp(const CyberBreaker());

class CyberBreaker extends StatelessWidget {
  const CyberBreaker({super.key});

  @override
  Widget build(BuildContext c) => MaterialApp(
    title: 'CYBER BREAKER X',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    ),
    home: const StartupScreen(),
  );
}

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  String status = 'Preparing your secure account...';
  String error = '';

  static const chars =
      'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';

  String randomText(int length) {
    final random = Random.secure();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }

  Future<void> start() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? username = prefs.getString('cbx_username');
      String? password = prefs.getString('cbx_password');
      bool isNew = username == null || password == null;

      for (int attempt = 0; attempt < 6; attempt++) {
        if (isNew) {
          username = 'CBX${randomText(12)}';
          password = randomText(32);
          await prefs.setString('cbx_username', username);
          await prefs.setString('cbx_password', password);
        }

        if (mounted) {
          setState(() => status = 'Connecting to CYBER BREAKER X server...');
        }

        final uri = Uri.parse('$apiBaseUrl/api/auth/${isNew ? 'register' : 'login'}');

        var response = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'password': password,
          }),
        ).timeout(const Duration(seconds: 30));

        if (!isNew && response.statusCode == 401) {
          response = await http.post(
            Uri.parse('$apiBaseUrl/api/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': password,
            }),
          ).timeout(const Duration(seconds: 30));
        }

        if (response.statusCode == 409) {
          isNew = true;
          continue;
        }

        final data = jsonDecode(response.body);

        if (response.statusCode >= 300) {
          throw Exception(data['error'] ?? 'Account connection failed');
        }

        final token = data['token'] as String;
        await prefs.setString('cbx_token', token);

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => Home(
              token: token,
              username: username!,
            ),
          ),
        );
        return;
      }

      throw Exception('Could not create a unique account. Please retry.');
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
          status = 'Connection failed';
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    start();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shield, size: 75, color: Colors.green),
            const SizedBox(height: 18),
            const Text(
              'CYBER BREAKER X',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(status),
            const SizedBox(height: 20),
            if (error.isEmpty)
              const CircularProgressIndicator()
            else ...[
              Text(error, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: start,
                child: const Text('RETRY'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class Mission { final String title,brief; const Mission(this.title,this.brief); }
const missions=<Mission>[
 Mission('SMALL — Input Validation','Create a function that trims input, rejects empty values, and accepts only letters and digits.'),
 Mission('MEDIUM — Authentication Logic','Implement a simulated login decision that verifies a password hash and limits repeated failed attempts.'),
 Mission('HARD — Security Log Analysis','Analyze sample security logs, count failed logins, and flag accounts over a threshold.'),
 Mission('EXTREME — Protocol Validation','Validate a simulated message header, version and length; reject malformed messages.'),
];
class Home extends StatefulWidget { final String token,username; const Home({super.key,required this.token,required this.username}); @override State<Home> createState()=>_HomeState(); }
class _HomeState extends State<Home> {
 int tab=0,unlocked=0,selected=0; late String sessionToken; final code=TextEditingController(),guild=TextEditingController(),query=TextEditingController(); String output='Training simulator ready'; List<dynamic> stats=[]; List<dynamic> guildResults=[],requests=[]; Map<String,String> get h=>{'Authorization':'Bearer $sessionToken','Content-Type':'application/json'};
 @override void initState(){super.initState();sessionToken=widget.token;refresh();}
 Future<dynamic> api(String path,{Map<String,dynamic>? body}) async {
   Future<http.Response> send() async {
     if(body==null) return http.get(Uri.parse('$apiBaseUrl$path'),headers:h);
     return http.post(Uri.parse('$apiBaseUrl$path'),headers:h,body:jsonEncode(body));
   }
   var r=await send();
   if(r.statusCode==401){
     final prefs=await SharedPreferences.getInstance();
     final username=prefs.getString('cbx_username');
     final password=prefs.getString('cbx_password');
     if(username==null||password==null) throw Exception('Saved account not found.');
     final login=await http.post(
       Uri.parse('$apiBaseUrl/api/auth/login'),
       headers:{'Content-Type':'application/json'},
       body:jsonEncode({'username':username,'password':password}),
     );
     final data=jsonDecode(login.body);
     if(login.statusCode>=300) throw Exception(data['error']??'Automatic login failed.');
     sessionToken=data['token'];
     await prefs.setString('cbx_token',sessionToken);
     r=await send();
   }
   final d=r.body.isEmpty?{}:jsonDecode(r.body);
   if(r.statusCode>=300) throw Exception(d['error']??'Request failed');
   return d;
 }
 Future<void> refresh() async {try{final p=await api('/api/missions/progress');final s=await api('/api/missions/stats');if(mounted)setState(()=>{unlocked=(p['unlocked'] as int?)??0,stats=(s['missions'] as List?)??[]});}catch(e){if(mounted)setState(()=>output='Could not load online progress: $e');}}
 Future<void> submit() async {if(selected>unlocked){setState(()=>output='FAILED — complete the previous mission first.');return;}setState(()=>output='Checking submission…');try{final d=await api('/api/missions/submit',body:{'mission':selected,'code':code.text});await refresh();if(!mounted)return;setState(()=>output='${d['result']} — ${d['message']}');}catch(e){setState(()=>output='Submission error: $e');}}
 Future<void> searchGuild() async {try{final d=await api('/api/guilds/search?q=${Uri.encodeComponent(query.text)}');setState(()=>guildResults=d as List);}catch(e){setState(()=>output='$e');}}
 Future<void> requestGuild(int id) async {try{await api('/api/guilds/$id/request',body:{});setState(()=>output='Join request sent. Wait for the Guild owner.');}catch(e){setState(()=>output='$e');}}
 Future<void> loadRequests() async {try{final d=await api('/api/owner/requests');setState(()=>requests=d as List);}catch(e){setState(()=>output='$e');}}
 Future<void> decide(int id,String decision) async {try{await api('/api/owner/requests/$id',body:{'decision':decision});await loadRequests();setState(()=>output='Request $decision' );}catch(e){setState(()=>output='$e');}}
 @override void dispose(){code.dispose();guild.dispose();query.dispose();super.dispose();}
 Widget codePage()=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('CODING WORKSPACE',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),const Text('Safe, simulated coding challenges. Attempts are unlimited.'),DropdownButton<int>(isExpanded:true,value:selected,items:[for(int i=0;i<4;i++)DropdownMenuItem(value:i,enabled:i<=unlocked,child:Text('${i+1}. ${missions[i].title}${i>unlocked?' 🔒':''}'))],onChanged:(v){if(v!=null&&v<=unlocked)setState(()=>{selected=v,output='Ready to submit.'});}),Card(child:Padding(padding:const EdgeInsets.all(12),child:Text(missions[selected].brief))),Expanded(child:TextField(controller:code,maxLines:null,expands:true,style:const TextStyle(fontFamily:'monospace'),decoration:const InputDecoration(hintText:'Write your solution here…',border:OutlineInputBorder()))),FilledButton(onPressed:submit,child:const Text('Submit — unlimited attempts')),Card(child:Padding(padding:const EdgeInsets.all(10),child:Text(output,style:TextStyle(color:output.startsWith('SUCCEEDED')?Colors.greenAccent:output.startsWith('FAILED')?Colors.orangeAccent:Colors.white))))]);
 Widget missionsPage()=>RefreshIndicator(onRefresh:refresh,child:ListView(children:[const Text('MISSION RESULTS',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),Text('Unlocked: ${unlocked+1} of 4'),for(int i=0;i<4;i++)...[_missionCard(i)]]));
 Widget _missionCard(int i){final row=stats.cast<dynamic?>().firstWhere((x)=>x?['mission']==i,orElse:()=>null);final ok=row?['succeeded']??0,fail=row?['failed']??0,total=row?['total']??0;return Card(child:ListTile(title:Text(missions[i].title),subtitle:Text('Total attempts: $total  •  Succeeded: $ok  •  Failed: $fail\n${i<=unlocked?'Unlocked':'Locked — pass previous mission'}'),isThreeLine:true,leading:Icon(i<=unlocked?Icons.lock_open:Icons.lock),trailing:i<unlocked?const Icon(Icons.check_circle,color:Colors.green):null,onTap:i<=unlocked?(){setState(()=>{selected=i,tab=0});}:null));}
 Widget terminalPage()=>ListView(children:[Text('SIMULATED TERMINAL',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),SizedBox(height:12),Text(r'$ help'),Text('help · status · missions · clear'),Text('Training sandbox only — external commands are disabled.')]);
 Widget profilePage()=>ListView(children:[Text('Logged in: ${widget.username}'),const Text('Account recovery requires Guild owner/admin reset because no email is collected.'),const Text('Monitoring is not enabled in this build.')]);
 Widget guildPage()=>ListView(padding:const EdgeInsets.all(12),children:[const Text('GUILD',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),TextField(controller:guild,decoration:const InputDecoration(labelText:'Create Guild (owner chooses name)')),FilledButton(onPressed:()async{try{final d=await api('/api/guilds',body:{'name':guild.text});setState(()=>output='Guild created: ${d['name']}');}catch(e){setState(()=>output='$e');}},child:const Text('Create Guild')),TextField(controller:query,decoration:const InputDecoration(labelText:'Search Guild')),FilledButton.tonal(onPressed:searchGuild,child:const Text('Search')),for(final g in guildResults)Card(child:ListTile(title:Text(g['name']),subtitle:Text('Members: ${g['member_count']}/4'),trailing:TextButton(onPressed:()=>requestGuild(g['id']),child:const Text('Request to join')))),const Divider(),FilledButton.tonal(onPressed:loadRequests,child:const Text('Owner: View join requests')),for(final r in requests)Card(child:ListTile(title:Text(r['username']),subtitle:Text(r['name']),trailing:Wrap(children:[IconButton(onPressed:()=>decide(r['id'],'accept'),icon:const Icon(Icons.check,color:Colors.green)),IconButton(onPressed:()=>decide(r['id'],'reject'),icon:const Icon(Icons.close,color:Colors.red))]))),Text(output)]);
 @override Widget build(BuildContext c){final pages=[codePage(),terminalPage(),missionsPage(),profilePage()];return Scaffold(appBar:AppBar(title:const Text('CYBER BREAKER X'),actions:[IconButton(tooltip:'Guild',onPressed:()=>showModalBottomSheet(context:context,isScrollControlled:true,builder:(_)=>SizedBox(height:600,child:guildPage())),icon:const Icon(Icons.groups)),IconButton(tooltip:'Settings',onPressed:()=>setState(()=>tab=3),icon:const Icon(Icons.settings))]),body:Padding(padding:const EdgeInsets.all(16),child:pages[tab]),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.code),label:'Code'),NavigationDestination(icon:Icon(Icons.terminal),label:'Terminal'),NavigationDestination(icon:Icon(Icons.flag),label:'Missions'),NavigationDestination(icon:Icon(Icons.person),label:'Profile')]));}
}
