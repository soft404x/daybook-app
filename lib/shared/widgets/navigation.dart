import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/daybook.dart';
import '../../app/l10n/strings.dart';


enum DaybookTab {
  journal,
  calendar,
  reflect,
  insights,
  settings;

  String get path => '/$name';
  String label(Strings s) => switch (this) {
    journal => s.journal,
    calendar => s.calendar,
    reflect => s.reflect,
    insights => s.insights,
    settings => s.settings,
  };
}

class DaybookNavBar extends StatelessWidget {
  const DaybookNavBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });
  final DaybookTab selected;
  final ValueChanged<DaybookTab> onSelected;
  @override
  Widget build(BuildContext context) {
    final labels=[for(final tab in DaybookTab.values) tab.label(context.strings)];
    void select(int index)=>onSelected(DaybookTab.values[index]);
    final palette=context.tokens;
    final dark=Theme.of(context).brightness==Brightness.dark;
    if(Platform.isIOS||Platform.isAndroid){
      return _SystemTabs(
        key:ValueKey(dark),
        onSelect:select,
        config:{
          'index':selected.index,
          'labels':labels,
          'dark':dark,
          'surface':palette.background.toARGB32(),
          'indicator':palette.line.toARGB32(),
          'ink':palette.ink.toARGB32(),
          'muted':palette.muted.toARGB32(),
        },
      );
    }

    // Desktop hosts and widget tests don't embed a mobile platform view.
    const icons=[Icons.menu_book,Icons.calendar_month,Icons.auto_awesome,Icons.bar_chart,Icons.settings];
    return NavigationBar(
      selectedIndex:selected.index,
      onDestinationSelected:select,
      destinations:[
        for(final tab in DaybookTab.values)
          NavigationDestination(icon:Icon(icons[tab.index]),label:labels[tab.index]),
      ],
    );
  }
}

class _SystemTabs extends StatefulWidget{
  const _SystemTabs({super.key,required this.config,required this.onSelect});
  final Map<String,Object> config;
  final ValueChanged<int> onSelect;
  @override State<_SystemTabs> createState()=>_SystemTabsState();
}

class _SystemTabsState extends State<_SystemTabs>{
  static const viewType='daybook/tabs';
  MethodChannel? _channel;
  double _height=Platform.isIOS?DaybookTokens.iosTabs:DaybookTokens.androidTabs;

  Future<void> _created(int id)async{
    if(!mounted)return;
    _channel?.setMethodCallHandler(null);
    final channel=_channel=MethodChannel('$viewType/$id');
    channel.setMethodCallHandler((call)async{
      if(call.method!='select'||!mounted)return;
      final index=call.arguments;
      if(index is int && index>=0 && index<DaybookTab.values.length){
        widget.onSelect(index);
      }
    });
    await _update();
    if(!Platform.isIOS||!mounted)return;
    final height=await channel.invokeMethod<double>('height');
    if(mounted && channel==_channel && height!=null && height!=_height){
      setState(()=>_height=height);
    }
  }

  @override
  void didUpdateWidget(_SystemTabs oldWidget){
    super.didUpdateWidget(oldWidget);
    unawaited(_update());
  }

  Future<void> _update()async{
    await _channel?.invokeMethod<void>('update',widget.config);
  }

  @override
  void dispose(){
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    final inset=MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color:context.tokens.background,
      child:SizedBox(
        height:_height+inset,
        child:Platform.isIOS
          ?UiKitView(viewType:viewType,creationParams:widget.config,creationParamsCodec:const StandardMessageCodec(),onPlatformViewCreated:_created)
          :Padding(padding:EdgeInsets.only(bottom:inset),child:AndroidView(
            viewType:viewType,creationParams:widget.config,creationParamsCodec:const StandardMessageCodec(),onPlatformViewCreated:_created,
          )),
      ),
    );
  }
}
