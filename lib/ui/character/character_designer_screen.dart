// dart format off
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';
import 'package:material_ui/material_ui.dart';

/// Landscape-first character appearance editor and wardrobe.
class CharacterDesignerScreen extends ConsumerStatefulWidget {
  /// Creates the landscape-first wardrobe editor.
  const CharacterDesignerScreen({this.onClose, this.onSaved, super.key});

  /// Closes the editor when supplied by the owning route.
  final VoidCallback? onClose;

  /// Receives the appearance after it has been persisted.
  final ValueChanged<CharacterAppearanceProfile>? onSaved;

  @override
  ConsumerState<CharacterDesignerScreen> createState() => _CharacterDesignerScreenState();
}

class _CharacterDesignerScreenState extends ConsumerState<CharacterDesignerScreen>
    with SingleTickerProviderStateMixin {
  static const _categories = ['Typ & Hautton', 'Haare & Kopf', 'Oberteile', 'Beine & Schuhe', 'Kurs-Badges & Extras'];
  static const _badges = <Map<String, Object>>[
    {'id':'badge_seedling_starter','label':'Keimlings-Starter','icon':Icons.eco,'idReq':'T1_E04','type':'skillMilestone'},
    {'id':'badge_indoor_basics','label':'Indoor-Basics-Absolvent','icon':Icons.school,'idReq':'indoor_basics','type':'courseReward'},
    {'id':'badge_light_climate','label':'Licht-&-Klima-Kenner','icon':Icons.wb_sunny,'idReq':'T1_E03','type':'skillMilestone'},
    {'id':'badge_hydro_pioneer','label':'Hydro-Pionier','icon':Icons.water_drop,'idReq':'T7_S1','type':'skillMilestone'},
    {'id':'badge_living_soil','label':'Living-Soil-Meister','icon':Icons.grass,'idReq':'T1_S2','type':'skillMilestone'},
  ];
  static const _skins = [0xFFFFE6CE,0xFFF6D6B8,0xFFE0AE8A,0xFFC98D68,0xFF9C6248,0xFF704332];
  static const _colors = [0xFF4F9D69,0xFF356D49,0xFF66834F,0xFFFAF0E4,0xFFE0C7A1,0xFFC66B45,0xFF9B4D36,0xFF78AFC9,0xFF416A91,0xFF253D5D,0xFF76517D,0xFFD4A62A,0xFF343A38,0xFF604638,0xFFD88791,0xFFF4F0E8,0xFF202020];

  Map<String, dynamic> _catalog = {};
  bool _loading = true;
  int _category = 0;
  late CharacterAppearanceProfile _draft;
  late CharacterAppearanceProfile _preview;
  WardrobeEntitlement? _entitlement;
  String _action = 'idle';
  double _yaw = 0;
  String? _previewOnly;
  bool _saving = false;
  late final AnimationController _previewAnimation;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(characterAppearanceProvider);
    _preview = _draft;
    _previewAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    unawaited(_loadCatalog());
  }

  @override
  void dispose() {
    _previewAnimation.dispose();
    super.dispose();
  }

  void _playAction(String action) {
    setState(() => _action = action);
    if (action == 'idle') {
      _previewAnimation
        ..stop()
        ..value = 0;
    } else {
      _previewAnimation.forward(from: 0);
    }
  }

  Future<void> _loadCatalog() async {
    try {
      final raw = await rootBundle.loadString('game_assets/runtime/data/character_wardrobe_catalog.json');
      final decoded = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      if (mounted) setState(() { _catalog = decoded; _loading = false; });
    } on Object {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _items {
    final raw = _catalog['items'];
    return raw is List
        ? raw
              .whereType<Map<String, dynamic>>()
              .map(Map<String, dynamic>.from)
              .toList()
        : const [];
  }

  List<Map<String, dynamic>> get _packs {
    final raw = _catalog['packs'];
    return raw is List
        ? raw
              .whereType<Map<String, dynamic>>()
              .map(Map<String, dynamic>.from)
              .toList()
        : const [];
  }
  WardrobeEntitlement get _access => _entitlement ?? WardrobeEntitlement(
    completedUnitIds: const {}, completedStageIds: const {}, completedCourseIds: const {},
  );

  UnlockRequirement _requirement(Map<String, dynamic> item) {
    final raw = item['unlock'];
    final unlock = raw is Map<String, dynamic>
        ? raw
        : const <String, dynamic>{};
    return UnlockRequirement(
      type: UnlockType.values.firstWhere((v) => v.name == unlock['type'], orElse: () => UnlockType.freeBasic),
      requiredCourseOrSkillId: unlock['requiredCourseOrSkillId'] as String?,
      iapPackId: unlock['iapPackId'] as String?,
      displayPriceLabel: unlock['displayPriceLabel'] as String?,
    );
  }

  String _hint(UnlockRequirement req) {
    const labels = {
      'indoor_basics':'Indoor-Basics-Kurs',
      'T1_E04':'Keimlings- und Substrat-Grundlagen',
      'T1_E03':'Licht-Grundlagen',
      'T7_S1':'Hydroponik-Grundlagen',
      'T1_S2':'Substrat-Mastery',
      'T1_S3':'Master-Grower-Meilenstein',
      'T7_S3':'Hydro-Mastery',
    };
    final id = req.requiredCourseOrSkillId ?? '';
    return 'Wird freigeschaltet durch Kurs/Skill: ${labels[id] ?? id}';
  }

  void _selectItem(Map<String, dynamic> item) {
    final slotName = item['slot'] as String? ?? '';
    final slots = WardrobeSlot.values.where((v) => v.name == slotName);
    if (slots.isEmpty) return;
    final slot = slots.first;
    final id = item['id'] as String? ?? '';
    final unlocked = _access.isUnlocked(_requirement(item));
    final previewNext = _preview.copyWith(
      selectedItemIds: {..._preview.selectedItemIds, slot:id},
      chestBadgeId: slot == WardrobeSlot.chestBadge ? id : _preview.chestBadgeId,
    );
    final draftNext = _draft.copyWith(
      selectedItemIds: {..._draft.selectedItemIds, slot:id},
      chestBadgeId: slot == WardrobeSlot.chestBadge ? id : _draft.chestBadgeId,
    );
    setState(() {
      if (unlocked) {
        _draft = draftNext;
        _preview = draftNext;
        _previewOnly = null;
      } else {
        _preview = previewNext;
        _previewOnly = id;
      }
    });
  }

  void _chooseBadge(Map<String, Object> badge) {
    final requirement = UnlockRequirement(
      type: UnlockType.values.byName(badge['type']! as String),
      requiredCourseOrSkillId: badge['idReq']! as String,
    );
    final id = badge['id']! as String;
    final unlocked = _access.isUnlocked(requirement);
    final previewNext = _preview.copyWith(
      selectedItemIds: {..._preview.selectedItemIds, WardrobeSlot.chestBadge:id},
      chestBadgeId:id,
    );
    final draftNext = _draft.copyWith(
      selectedItemIds: {..._draft.selectedItemIds, WardrobeSlot.chestBadge:id},
      chestBadgeId:id,
    );
    setState(() {
      if (unlocked) {
        _draft = draftNext;
        _preview = draftNext;
        _previewOnly = null;
      } else {
        _preview = previewNext;
        _previewOnly = id;
      }
    });
  }

  void _setColor(String slot, int color) {
    CharacterAppearanceProfile applyColor(CharacterAppearanceProfile base) =>
        switch (slot) {
          'skin' => base.copyWith(skinTone:color),
          'hair' => base.copyWith(hairColor:color),
          'top' => base.copyWith(topColor:color),
          'bottom' => base.copyWith(bottomColor:color),
          'shoes' => base.copyWith(shoeColor:color),
          _ => base.copyWith(accentColor:color),
        };
    final previewNext = applyColor(_preview);
    final draftNext = applyColor(_draft);
    setState(() {
      _preview = previewNext;
      _draft = draftNext;
    });
  }

  void _randomLook() {
    final random = math.Random();
    final selected = <WardrobeSlot, String>{};
    for (final slot in [WardrobeSlot.hair,WardrobeSlot.top,WardrobeSlot.bottom,WardrobeSlot.shoes,WardrobeSlot.accessory]) {
      final choices = _items.where((item) => item['slot'] == slot.name && _access.isUnlocked(_requirement(item))).toList();
      if (choices.isNotEmpty) selected[slot] = choices[random.nextInt(choices.length)]['id'] as String;
    }
    final next = _draft.copyWith(selectedItemIds:selected);
    setState(() { _draft=next; _preview=next; _previewOnly=null; });
  }

  Future<void> _showPack(Map<String, dynamic> pack) async {
    final id = pack['id'] as String? ?? '';
    final price = pack['displayPriceLabel'] as String? ?? 'Preis nicht verfügbar';
    final ids = (pack['items'] as List? ?? const []).whereType<String>().toList();
    CharacterAppearanceProfile? unlockedPackAppearance;
    await showModalBottomSheet<void>(
      context:context,
      showDragHandle:true,
      builder:(sheetContext) => StatefulBuilder(builder:(context, updateSheet) {
        final unlocked = _access.isUnlocked(UnlockRequirement(type:UnlockType.iapPack,iapPackId:id));
        return SafeArea(child:Padding(
          padding:const EdgeInsets.fromLTRB(20,8,20,24),
          child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Text(pack['name'] as String? ?? 'Outfit-Pack',style:Theme.of(context).textTheme.titleLarge),
            const SizedBox(height:8),
            Text('$price · Optionales Kosmetik-Pack'),
            const SizedBox(height:12),
            const Text('Komplettes Kosmetik-Set · Fairer Festpreis · 0 % Spielvorteile'),
            Text('${ids.length} kosmetische Teile im Set'),
            const SizedBox(height:12),
            FilledButton.icon(
              key:Key('wardrobe-pack-preview-$id'),
              onPressed:(){
                final selectedPreview=Map<WardrobeSlot,String>.from(_preview.selectedItemIds);
                final selectedDraft=Map<WardrobeSlot,String>.from(_draft.selectedItemIds);
                for(final item in _items.where((entry)=>ids.contains(entry['id']))) {
                  final slot=WardrobeSlot.values.where((v)=>v.name==item['slot']);
                  if(slot.isNotEmpty) {
                    selectedPreview[slot.first]=item['id'] as String;
                    selectedDraft[slot.first]=item['id'] as String;
                  }
                }
                setState(()=>_preview=_preview.copyWith(selectedItemIds:selectedPreview));
                _previewOnly=id;
                if(unlocked) {
                  unlockedPackAppearance=_draft.copyWith(selectedItemIds:selectedDraft);
                }
                Navigator.of(sheetContext).pop();
              },
              icon:const Icon(Icons.checkroom),
              label:const Text('Komplettes Set anprobieren'),
            ),
            if(kDebugMode) SwitchListTile(
              key:Key('wardrobe-pack-dev-unlock-$id'),
              title:const Text('Nur im Debug: Test-Freischaltung'),
              value:unlocked,
              onChanged:(value){if(value){_access.unlockPackForDevPreview(id);}else{_access.lockPackForDevPreview(id);}updateSheet((){});},
            ),
            TextButton(onPressed:()=>Navigator.of(sheetContext).pop(),child:const Text('Schließen')),
          ]),
        ));
      }),
    );
    if (!mounted) return;
    final unlocked = _access.isUnlocked(UnlockRequirement(type:UnlockType.iapPack,iapPackId:id));
    if(unlocked && unlockedPackAppearance != null) {
      setState(() {
        _draft = unlockedPackAppearance!;
        _preview = unlockedPackAppearance!;
        _previewOnly = null;
      });
    }
  }

  Future<void> _save() async {
    setState(()=>_saving=true);
    ref.read(characterAppearanceProvider.notifier).update(_draft);
    widget.onSaved?.call(_draft);
    if(!mounted)return;
    setState(()=>_saving=false);
    widget.onClose?.call();
    if(widget.onClose==null) Navigator.of(context).maybePop();
  }

  Widget _palette(String slot,List<int> colors) => Wrap(spacing:8,runSpacing:8,children:[
    for(final color in colors) InkWell(
      key:ValueKey('wardrobe-color-$slot-$color'),
      onTap:()=>_setColor(slot,color),
      child:Container(width:30,height:30,decoration:BoxDecoration(
        color:Color(color),shape:BoxShape.circle,
        border:Border.all(color:Theme.of(context).colorScheme.onSurface,width:2),
      )),
    ),
  ]);

  Widget _badgeRow(Map<String,Object> badge) {
    final requirement=UnlockRequirement(
      type:UnlockType.values.byName(badge['type']! as String),
      requiredCourseOrSkillId:badge['idReq']! as String,
    );
    final unlocked=_access.isUnlocked(requirement);
    final id=badge['id']! as String;
    return ListTile(
      key:Key('wardrobe-badge-$id'),
      leading:CircleAvatar(child:Icon(badge['icon']! as IconData)),
      title:Text(badge['label']! as String),
      subtitle:Text(unlocked?'Freigeschaltet ★':_hint(requirement)),
      trailing:Icon(unlocked?Icons.star:Icons.school_outlined,color:unlocked?Colors.amber:null),
      onTap:()=>_chooseBadge(badge),
    );
  }

  Widget _itemRow(Map<String,dynamic> item) {
    final id=item['id'] as String? ?? '';
    final req=_requirement(item);
    final unlocked=_access.isUnlocked(req);
    return ListTile(
      key:Key('wardrobe-item-$id'),
      title:Text(item['label'] as String? ?? id),
      subtitle:Text(unlocked?'Freigeschaltet ★':_hint(req)),
      leading:Icon(unlocked?Icons.checkroom:Icons.school_outlined),
      onTap:()=>_selectItem(item),
    );
  }

  Widget _categoryContent() {
    if(_category==0) return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Körperbau'),
      Wrap(spacing:8,children:[
        ChoiceChip(label:const Text('Männlich'),selected:_preview.bodyType==CharacterBodyType.male,onSelected:(_){
          final previewNext=_preview.copyWith(bodyType:CharacterBodyType.male);
          final draftNext=_draft.copyWith(bodyType:CharacterBodyType.male);
          setState(() { _preview = previewNext; _draft = draftNext; });
        }),
        ChoiceChip(label:const Text('Weiblich'),selected:_preview.bodyType==CharacterBodyType.female,onSelected:(_){
          final previewNext=_preview.copyWith(bodyType:CharacterBodyType.female);
          final draftNext=_draft.copyWith(bodyType:CharacterBodyType.female);
          setState(() { _preview = previewNext; _draft = draftNext; });
        }),
      ]),
      const SizedBox(height:12),const Text('Hautton'),_palette('skin',_skins),
    ]);
    const slots=[<String>{},{'hair'},{'top'},{'bottom','shoes'},{'accessory','chestBadge','shirtPrint'}];
    final items=_items.where((item)=>slots[_category].contains(item['slot']));
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      if(_category==1)...[const Text('Haar- und Mützenfarbe'),_palette('hair',_colors)],
      if(_category==2)...[const Text('Oberteilfarbe'),_palette('top',_colors)],
      if(_category==3)...[const Text('Hosenfarbe'),_palette('bottom',_colors),const Text('Schuhfarbe'),_palette('shoes',_colors)],
      if(_category==4)...[
        const Text('Akzentfarbe'),_palette('accent',_colors),
        const Padding(padding:EdgeInsets.only(top:12),child:Text('Akademie-Abzeichen')),
        for(final badge in _badges) _badgeRow(badge),
      ],
      for(final item in items) _itemRow(item),
    ]);
  }

  Widget _packsSection() => Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const Divider(height:24),
    const Text('OPTIONALE OUTFIT-PACKS',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1)),
    for(final pack in _packs) ListTile(
      key:Key('wardrobe-pack-${pack['id']}'),
      leading:const Icon(Icons.sell_outlined),
      title:Text(pack['name'] as String? ?? 'Outfit-Pack'),
      subtitle:Text('${pack['displayPriceLabel'] ?? 'Preis nicht verfügbar'} · Kosmetik · 0 % Spielvorteile'),
      trailing:const Icon(Icons.chevron_right),
      onTap:()=>_showPack(pack),
    ),
  ]);

  @override
  Widget build(BuildContext context) {
    final async=ref.watch(wardrobeEntitlementProvider);
    _entitlement=async.value ?? _entitlement;
    final dark=Theme.of(context).brightness==Brightness.dark;
    final panel=dark?const Color(0xFF242924):const Color(0xFFFAF0E4);
    final border=dark?const Color(0xFF778575):const Color(0xFF2C221E);
    return Scaffold(
      backgroundColor:Theme.of(context).scaffoldBackgroundColor,
      appBar:AppBar(
        title:const Text('Charakter-Designer & Kleiderschrank'),
        leading:IconButton(onPressed:widget.onClose??()=>Navigator.of(context).maybePop(),icon:const Icon(Icons.arrow_back)),
        actions:[TextButton.icon(key:const Key('wardrobe-random-look'),onPressed:_randomLook,icon:const Icon(Icons.shuffle),label:const Text('Zufalls-Look'))],
      ),
      body:_loading?const Center(child:CircularProgressIndicator()):LayoutBuilder(builder:(context,constraints){
        return Padding(
          padding:const EdgeInsets.all(12),
          child:Row(children:[
            Expanded(flex:5,child:Card(color:panel,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:border,width:2)),child:Column(children:[
              Expanded(child:GestureDetector(
                key:const Key('wardrobe-character-stage'),
                onHorizontalDragUpdate:(details)=>setState(()=>_yaw=(_yaw+details.delta.dx*1.2)%360),
                child:SizedBox(
                  width:double.infinity,
                  child:AnimatedBuilder(
                    animation:_previewAnimation,
                    builder:(context,_)=>Modular3DCharacterSprite(
                      key:const Key('wardrobe-modular-character'),
                      appearance:_preview,
                      animationActionId:_action,
                      yawDegrees:_yaw,
                      animationPhase:_previewAnimation.value,
                    ),
                  ),
                ),
              )),
              Wrap(spacing:4,alignment:WrapAlignment.center,children:[
                for(final action in const [
                  'idle',
                  'walk',
                  'run',
                  'inspect',
                  'wave',
                  'water_plant',
                  'harvest',
                  'celebrate',
                ])
                  ChoiceChip(
                    key:Key('wardrobe-animation-$action'),
                    label:Text(switch(action){
                      'idle'=>'Idle',
                      'walk'=>'Gehen',
                      'run'=>'Laufen',
                      'inspect'=>'Untersuchen',
                      'wave'=>'Winken',
                      'water_plant'=>'Gießen',
                      'harvest'=>'Ernten',
                      _=>'Jubeln',
                    }),
                    selected:_action==action,onSelected:(_)=>_playAction(action),
                  ),
              ]),
              if(_previewOnly!=null) const Padding(padding:EdgeInsets.all(4),child:Text('Nur Vorschau – nicht gespeichert')),
              Padding(padding:const EdgeInsets.all(12),child:SizedBox(width:double.infinity,child:FilledButton(
                key:const Key('wardrobe-save'),onPressed:_saving?null:_save,
                child:Text(_saving?'Speichert …':'Speichern / Weiter'),
              ))),
            ]))),
            const SizedBox(width:12),
            Expanded(flex:6,child:Card(color:panel,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:border,width:2)),child:Column(children:[
              SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[
                for(var i=0;i<_categories.length;i++) Padding(
                  padding:const EdgeInsets.symmetric(horizontal:3,vertical:8),
                  child:ChoiceChip(key:Key('wardrobe-category-$i'),label:Text(_categories[i]),selected:_category==i,onSelected:(_)=>setState(()=>_category=i)),
                ),
              ])),
              Expanded(child:ListView(padding:const EdgeInsets.fromLTRB(12,4,12,12),children:[_categoryContent(),_packsSection()])),
            ]))),
          ]),
        );
      }),
    );
  }
}
// dart format on
