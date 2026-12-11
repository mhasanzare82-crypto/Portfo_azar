import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/typography/typography_settings.dart';

class TypographySettingsPage extends StatefulWidget {
  const TypographySettingsPage({super.key});
  @override State<TypographySettingsPage> createState()=>_TypographySettingsPageState();
}

class _TypographySettingsPageState extends State<TypographySettingsPage> {
  final _settings=TypographySettings.instance;
  bool _saving=false;
  double? _previewTextSize,_previewNumberSize,_previewSymbolSize;

  Future<void> _update({double? textSize,double? numberSize,double? symbolSize,String? textFont,String? numberFont}) async {
    if(_saving)return;
    setState(()=>_saving=true);
    try {
      await _settings.update(textSize:textSize,numberSize:numberSize,symbolSize:symbolSize,textFont:textFont,numberFont:numberFont);
    } catch(error) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('ذخیره تنظیمات فونت ناموفق بود: '+error.toString())));
    } finally {if(mounted)setState(()=>_saving=false);}
  }

  Widget _sizeControl({required String title,required String description,required double value,required double min,required double max,required ValueChanged<double> onCommit}) =>
    Card(child:Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(title,style:Theme.of(context).textTheme.titleMedium)),Text(value.toStringAsFixed(0)+' px',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold))]),
      Text(description,style:Theme.of(context).textTheme.bodySmall),
      Slider(value:value.clamp(min,max).toDouble(),min:min,max:max,divisions:(max-min).round(),label:value.toStringAsFixed(0)+' px',
        onChanged:_saving?null:(next)=>setState((){
          if(title=='اندازه نوشته‌ها')_previewTextSize=next;
          if(title=='اندازه اعداد و ارقام')_previewNumberSize=next;
          if(title=='اندازه علائم و نمادها')_previewSymbolSize=next;
        }),
        onChangeEnd:_saving?null:onCommit),
    ])));

  Widget _fontControl({required String title,required String description,required String value,required ValueChanged<String?> onChanged}) =>
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:4),
      Text(description,style:Theme.of(context).textTheme.bodySmall),const SizedBox(height:10),
      DropdownButtonFormField<String>(value:value,isExpanded:true,decoration:const InputDecoration(border:OutlineInputBorder()),
        items:TypographySettings.fontFamilies.map((family)=>DropdownMenuItem(value:family,child:Text(family,style:GoogleFonts.getFont(family,fontSize:16)))).toList(),
        onChanged:_saving?null:onChanged),
    ])));

  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('تنظیمات فونت')),
    body:AnimatedBuilder(animation:_settings,builder:(context,_){
      final textSize=_previewTextSize??_settings.textSize;
      final numberSize=_previewNumberSize??_settings.numberSize;
      final symbolSize=_previewSymbolSize??_settings.symbolSize;
      return ListView(padding:const EdgeInsets.all(12),children:[
        const ListTile(contentPadding:EdgeInsets.zero,title:Text('اندازه فونت'),subtitle:Text('اندازه هر گروه مستقل ذخیره می‌شود.')),
        _sizeControl(title:'اندازه نوشته‌ها',description:'عنوان‌ها، توضیحات، برچسب‌ها و متن‌های عمومی',value:textSize,min:12,max:24,onCommit:(v)=>_update(textSize:v)),
        _sizeControl(title:'اندازه اعداد و ارقام',description:'قیمت‌ها، موجودی، حجم، درصد و مقادیر مالی',value:numberSize,min:12,max:30,onCommit:(v)=>_update(numberSize:v)),
        _sizeControl(title:'اندازه علائم و نمادها',description:'آیکون‌ها و نمادهای رابط کاربری',value:symbolSize,min:12,max:40,onCommit:(v)=>_update(symbolSize:v)),
        const Divider(height:28),
        const ListTile(contentPadding:EdgeInsets.zero,title:Text('نوع فونت'),subtitle:Text('فونت‌ها هنگام نیاز از Google Fonts دریافت و در حافظه موقت نگهداری می‌شوند.')),
        _fontControl(title:'فونت نوشته‌ها',description:'فونت عنوان‌ها و متن‌های عمومی',value:_settings.textFont,onChanged:(v){if(v!=null)_update(textFont:v);}),
        _fontControl(title:'فونت اعداد و ارقام',description:'فونت مستقل برای نمایش قیمت‌ها و مقادیر عددی',value:_settings.numberFont,onChanged:(v){if(v!=null)_update(numberFont:v);}),
        const SizedBox(height:8),
        Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('پیش‌نمایش'),const SizedBox(height:8),
          Text('نمونه نوشته فارسی برای بررسی فونت',style:GoogleFonts.getFont(_settings.textFont,fontSize:textSize)),
          Text('BTCUSDT  ۱۲۳۴۵۶٫۷۸  +۲٫۵۰٪',style:GoogleFonts.getFont(_settings.numberFont,fontSize:numberSize)),
          Row(children:[Icon(Icons.trending_up,size:symbolSize),const SizedBox(width:12),Icon(Icons.account_balance_wallet_outlined,size:symbolSize),const SizedBox(width:12),Icon(Icons.settings_outlined,size:symbolSize)]),
        ]))),
        Align(alignment:Alignment.centerLeft,child:TextButton.icon(
          onPressed:_saving?null:() async {await _settings.reset();if(mounted)setState((){_previewTextSize=null;_previewNumberSize=null;_previewSymbolSize=null;});},
          icon:const Icon(Icons.restart_alt),label:const Text('بازگردانی تنظیمات پیش‌فرض'))),
        if(_saving)const LinearProgressIndicator(),const SizedBox(height:20),
      ]);
    }),
  );
}
