import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../repositories/account_repository.dart';
import '../repositories/asset_repository.dart';
import '../repositories/capital_management_repository.dart';

class AccountManagementPage extends StatefulWidget {
  const AccountManagementPage({super.key});
  @override
  State<AccountManagementPage> createState() => _AccountManagementPageState();
}
class _AccountManagementPageState extends State<AccountManagementPage> {
  final _accounts = AccountRepository();
  final _assetRepo = AssetRepository();
  final _capitalRepo = CapitalManagementRepository();
  Map<String, double> _capital = {};
  Map<String,double> _settings = {};
  List<Asset> _assets = [];
  bool _loading = true;
  @override
  void initState() { super.initState(); _reload(); }
  Future<void> _reload() async {
    setState(() => _loading = true);
    try {
      final values = await Future.wait([_accounts.getAccountSummary(),_assetRepo.getAllAssets(),_capitalRepo.getCapitalSummary()]);
      if (!mounted) return;
      setState(() { _settings = values[0] as Map<String,double>; _assets = values[1] as List<Asset>; _capital = values[2] as Map<String, double>; _loading = false; });
    } catch (e) { if (!mounted) return; setState(() => _loading = false); _message('بارگذاری ناموفق بود: ' + e.toString(), true); }
  }
  void _message(String value, [bool error = false]) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value),backgroundColor:error ? Colors.red : null));
  String _money(String key) => '\
  Future<void> _editSettings() async {
    final keys = ['سرمایه اولیه','تارگت روزانه','تارگت هفتگی','تارگت ماهانه'];
    final controllers = keys.map((k) => TextEditingController(text: (_settings[{'سرمایه اولیه':'initial_balance','تارگت روزانه':'daily_target_amount','تارگت هفتگی':'weekly_target_amount','تارگت ماهانه':'monthly_target_amount'}[k]] ?? 0).toString())).toList();
    final saved = await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('تنظیمات سرمایه و تارگت‌ها'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:List.generate(keys.length,(i)=>TextField(controller:controllers[i],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:keys[i]))))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ذخیره'))]));
    if (saved == true) {
      try {
        final values = controllers.map((c)=>double.tryParse(c.text.trim().replaceAll(',','.'))).toList();
        if (values.any((v)=>v == null || !v.isFinite || v < 0)) throw const FormatException('همه مقادیر باید عدد معتبر و غیرمنفی باشند.');
        await _accounts.saveAccountSettings(initialBalance:values[0]!,dailyTargetAmount:values[1]!,weeklyTargetAmount:values[2]!,monthlyTargetAmount:values[3]!);
        await _reload();
      } catch(e) { _message('ذخیره ناموفق بود: '+e.toString(),true); }
    }
    for(final c in controllers){c.dispose();}
  }
  Future<void> _addAsset() async {
    final symbol=TextEditingController(), name=TextEditingController();
    bool enabled=true;
    final result=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
      title:const Text('افزودن دارایی'),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:symbol,textCapitalization:TextCapitalization.characters,decoration:const InputDecoration(labelText:'نماد دارایی')),
        TextField(controller:name,decoration:const InputDecoration(labelText:'نام دارایی')),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('فعال'),value:enabled,onChanged:(v)=>setDialog(()=>enabled=v))]),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ثبت'))])));
    if(result==true){try{await _assetRepo.createAsset(Asset(assetSymbol:symbol.text,assetName:name.text,assetEnabled:enabled,createdAt:DateTime.now()));await _reload();}catch(e){_message('ثبت دارایی ناموفق بود: '+e.toString(),true);}}
    symbol.dispose();name.dispose();
  }
  Future<void> _delete(Asset asset) async {
    if(asset.assetId==null)return;
    try{await _assetRepo.deleteAsset(asset.assetId!);await _reload();}catch(e){_message(e.toString(),true);}
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar:AppBar(title:const Text('مدیریت حساب')),
    body:_loading ? const Center(child:CircularProgressIndicator()) : RefreshIndicator(onRefresh:_reload,child:ListView(padding:const EdgeInsets.all(16),children:[
      Row(children:[Expanded(child:Text('سرمایه و اهداف',style:Theme.of(context).textTheme.titleLarge)),IconButton(onPressed:_editSettings,icon:const Icon(Icons.edit))]),
      _row('سرمایه اولیه',_money('initial_balance')),
      _row('تارگت روزانه',_money('daily_target_amount')),
      _row('تارگت هفتگی',_money('weekly_target_amount')),
      _row('تارگت ماهانه',_money('monthly_target_amount')),
      const SizedBox(height:20),
      Text('وضعیت سرمایه',style:Theme.of(context).textTheme.titleLarge),
      _row('سرمایه فعلی',_capitalMoney('current_balance')),
      _row('سود و زیان تحقق‌یافته',_capitalMoney('realized_pnl')),
      _row('مجموع معاملات سودده',_capitalMoney('total_profit')),
      _row('مجموع معاملات ضررده',_capitalMoney('total_loss')),
      _row('تعداد معاملات بسته‌شده',(_capital['closed_trade_count'] ?? 0).toStringAsFixed(0)),
      const SizedBox(height:20),
      Row(children:[Expanded(child:Text('دارایی‌ها',style:Theme.of(context).textTheme.titleLarge)),IconButton(onPressed:_addAsset,icon:const Icon(Icons.add))]),
      if(_assets.isEmpty) const ListTile(title:Text('دارایی‌ای ثبت نشده است.')),
      ..._assets.map((a)=>Card(child:ListTile(title:Text(a.assetSymbol),subtitle:Text(a.assetName),leading:Icon(a.assetEnabled?Icons.check_circle_outline:Icons.pause_circle_outline),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='toggle'&&a.assetId!=null){await _assetRepo.setAssetEnabled(a.assetId!,!a.assetEnabled);await _reload();}else if(v=='delete'){await _delete(a);}},itemBuilder:(_)=>[PopupMenuItem(value:'toggle',child:Text(a.assetEnabled?'غیرفعال کردن':'فعال کردن')),const PopupMenuItem(value:'delete',child:Text('حذف'))])))),
    ])),
    floatingActionButton:FloatingActionButton.extended(onPressed:_addAsset,icon:const Icon(Icons.add),label:const Text('افزودن دارایی')));
  Widget _row(String label,String value)=>Card(child:ListTile(title:Text(label),trailing:Text(value)));
}
 + (_settings[key] ?? 0).toStringAsFixed(2);
  String _capitalMoney(String key) => '\
  Future<void> _editSettings() async {
    final keys = ['سرمایه اولیه','تارگت روزانه','تارگت هفتگی','تارگت ماهانه'];
    final controllers = keys.map((k) => TextEditingController(text: (_settings[{'سرمایه اولیه':'initial_balance','تارگت روزانه':'daily_target_amount','تارگت هفتگی':'weekly_target_amount','تارگت ماهانه':'monthly_target_amount'}[k]] ?? 0).toString())).toList();
    final saved = await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('تنظیمات سرمایه و تارگت‌ها'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:List.generate(keys.length,(i)=>TextField(controller:controllers[i],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:keys[i]))))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ذخیره'))]));
    if (saved == true) {
      try {
        final values = controllers.map((c)=>double.tryParse(c.text.trim().replaceAll(',','.'))).toList();
        if (values.any((v)=>v == null || !v.isFinite || v < 0)) throw const FormatException('همه مقادیر باید عدد معتبر و غیرمنفی باشند.');
        await _accounts.saveAccountSettings(initialBalance:values[0]!,dailyTargetAmount:values[1]!,weeklyTargetAmount:values[2]!,monthlyTargetAmount:values[3]!);
        await _reload();
      } catch(e) { _message('ذخیره ناموفق بود: '+e.toString(),true); }
    }
    for(final c in controllers){c.dispose();}
  }
  Future<void> _addAsset() async {
    final symbol=TextEditingController(), name=TextEditingController();
    bool enabled=true;
    final result=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
      title:const Text('افزودن دارایی'),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:symbol,textCapitalization:TextCapitalization.characters,decoration:const InputDecoration(labelText:'نماد دارایی')),
        TextField(controller:name,decoration:const InputDecoration(labelText:'نام دارایی')),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('فعال'),value:enabled,onChanged:(v)=>setDialog(()=>enabled=v))]),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ثبت'))])));
    if(result==true){try{await _assetRepo.createAsset(Asset(assetSymbol:symbol.text,assetName:name.text,assetEnabled:enabled,createdAt:DateTime.now()));await _reload();}catch(e){_message('ثبت دارایی ناموفق بود: '+e.toString(),true);}}
    symbol.dispose();name.dispose();
  }
  Future<void> _delete(Asset asset) async {
    if(asset.assetId==null)return;
    try{await _assetRepo.deleteAsset(asset.assetId!);await _reload();}catch(e){_message(e.toString(),true);}
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar:AppBar(title:const Text('مدیریت حساب')),
    body:_loading ? const Center(child:CircularProgressIndicator()) : RefreshIndicator(onRefresh:_reload,child:ListView(padding:const EdgeInsets.all(16),children:[
      Row(children:[Expanded(child:Text('سرمایه و اهداف',style:Theme.of(context).textTheme.titleLarge)),IconButton(onPressed:_editSettings,icon:const Icon(Icons.edit))]),
      _row('سرمایه اولیه',_money('initial_balance')),
      _row('تارگت روزانه',_money('daily_target_amount')),
      _row('تارگت هفتگی',_money('weekly_target_amount')),
      _row('تارگت ماهانه',_money('monthly_target_amount')),
      const SizedBox(height:20),
      Row(children:[Expanded(child:Text('دارایی‌ها',style:Theme.of(context).textTheme.titleLarge)),IconButton(onPressed:_addAsset,icon:const Icon(Icons.add))]),
      if(_assets.isEmpty) const ListTile(title:Text('دارایی‌ای ثبت نشده است.')),
      ..._assets.map((a)=>Card(child:ListTile(title:Text(a.assetSymbol),subtitle:Text(a.assetName),leading:Icon(a.assetEnabled?Icons.check_circle_outline:Icons.pause_circle_outline),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='toggle'&&a.assetId!=null){await _assetRepo.setAssetEnabled(a.assetId!,!a.assetEnabled);await _reload();}else if(v=='delete'){await _delete(a);}},itemBuilder:(_)=>[PopupMenuItem(value:'toggle',child:Text(a.assetEnabled?'غیرفعال کردن':'فعال کردن')),const PopupMenuItem(value:'delete',child:Text('حذف'))])))),
    ])),
    floatingActionButton:FloatingActionButton.extended(onPressed:_addAsset,icon:const Icon(Icons.add),label:const Text('افزودن دارایی')));
  Widget _row(String label,String value)=>Card(child:ListTile(title:Text(label),trailing:Text(value)));
}
 + (_capital[key] ?? 0).toStringAsFixed(2);
  Future<void> _editSettings() async {
    final keys = ['سرمایه اولیه','تارگت روزانه','تارگت هفتگی','تارگت ماهانه'];
    final controllers = keys.map((k) => TextEditingController(text: (_settings[{'سرمایه اولیه':'initial_balance','تارگت روزانه':'daily_target_amount','تارگت هفتگی':'weekly_target_amount','تارگت ماهانه':'monthly_target_amount'}[k]] ?? 0).toString())).toList();
    final saved = await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('تنظیمات سرمایه و تارگت‌ها'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:List.generate(keys.length,(i)=>TextField(controller:controllers[i],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:keys[i]))))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ذخیره'))]));
    if (saved == true) {
      try {
        final values = controllers.map((c)=>double.tryParse(c.text.trim().replaceAll(',','.'))).toList();
        if (values.any((v)=>v == null || !v.isFinite || v < 0)) throw const FormatException('همه مقادیر باید عدد معتبر و غیرمنفی باشند.');
        await _accounts.saveAccountSettings(initialBalance:values[0]!,dailyTargetAmount:values[1]!,weeklyTargetAmount:values[2]!,monthlyTargetAmount:values[3]!);
        await _reload();
      } catch(e) { _message('ذخیره ناموفق بود: '+e.toString(),true); }
    }
    for(final c in controllers){c.dispose();}
  }
  Future<void> _addAsset() async {
    final symbol=TextEditingController(), name=TextEditingController();
    bool enabled=true;
    final result=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
      title:const Text('افزودن دارایی'),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:symbol,textCapitalization:TextCapitalization.characters,decoration:const InputDecoration(labelText:'نماد دارایی')),
        TextField(controller:name,decoration:const InputDecoration(labelText:'نام دارایی')),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('فعال'),value:enabled,onChanged:(v)=>setDialog(()=>enabled=v))]),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('ثبت'))])));
    if(result==true){try{await _assetRepo.createAsset(Asset(assetSymbol:symbol.text,assetName:name.text,assetEnabled:enabled,createdAt:DateTime.now()));await _reload();}catch(e){_message('ثبت دارایی ناموفق بود: '+e.toString(),true);}}
    symbol.dispose();name.dispose();
  }
  Future<void> _delete(Asset asset) async {
    if(asset.assetId==null)return;
    try{await _assetRepo.deleteAsset(asset.assetId!);await _reload();}catch(e){_message(e.toString(),true);}
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar:AppBar(title:const Text('مدیریت حساب')),
    body:_loading ? const Center(child:CircularProgressIndicator()) : RefreshIndicator(onRefresh:_reload,child:ListView(padding:const EdgeInsets.all(16),children:[
      Row(children:[Expanded(child:Text('سرمایه و اهداف',style:Theme.of(context).textTheme.titleLarge)),IconButton(onPressed:_editSettings,icon:const Icon(Icons.edit))]),
      _row('سرمایه اولیه',_money('initial_balance')),
      _row('تارگت روزانه',_money('daily_target_amount')),
      _row('تارگت هفتگی',_money('weekly_target_amount')),
      _row('تارگت ماهانه',_money('monthly_target_amount')),
      const SizedBox(height:20),
      Row(children:[Expanded(child:Text('دارایی‌ها',style:Theme.of(context).textTheme.titleLarge)),IconButton(onPressed:_addAsset,icon:const Icon(Icons.add))]),
      if(_assets.isEmpty) const ListTile(title:Text('دارایی‌ای ثبت نشده است.')),
      ..._assets.map((a)=>Card(child:ListTile(title:Text(a.assetSymbol),subtitle:Text(a.assetName),leading:Icon(a.assetEnabled?Icons.check_circle_outline:Icons.pause_circle_outline),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='toggle'&&a.assetId!=null){await _assetRepo.setAssetEnabled(a.assetId!,!a.assetEnabled);await _reload();}else if(v=='delete'){await _delete(a);}},itemBuilder:(_)=>[PopupMenuItem(value:'toggle',child:Text(a.assetEnabled?'غیرفعال کردن':'فعال کردن')),const PopupMenuItem(value:'delete',child:Text('حذف'))])))),
    ])),
    floatingActionButton:FloatingActionButton.extended(onPressed:_addAsset,icon:const Icon(Icons.add),label:const Text('افزودن دارایی')));
  Widget _row(String label,String value)=>Card(child:ListTile(title:Text(label),trailing:Text(value)));
}
