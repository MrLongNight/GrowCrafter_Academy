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
    {'id':'badge_living_soil','label':'Living-Soil-Meister','icon':Icons.grass,'idReq':'T3_S3','type':'skillMilestone'},
  ];
  static const _removableSlots = {WardrobeSlot.accessory, WardrobeSlot.chestBadge, WardrobeSlot.shirtPrint};
  static const _skins = [0xFFFFE6CE,0xFFF6D6B8,0xFFE0AE8A,0xFFC98D68,0xFF9C6248,0xFF704332];
  static const _colors = [0xFF4F9D69,0xFF356D49,0xFF66834F,0xFFFAF0E4,0xFFE0C7A1,0xFFC66B45,0xFF9B4D36,0xFF78AFC9,0xFF416A91,0xFF253D5D,0xFF76517D,0xFFD4A62A,0xFF343A38,0xFF604638,0xFFD88791,0xFFF4F0E8,0xFF202020];

  Map<String, dynamic> _catalog = {};
  bool _loading = true;
  int _category = 0;
  final ScrollController _categoryScrollController = ScrollController();
  late CharacterAppearanceProfile _draft;
  late CharacterAppearanceProfile _preview;
  WardrobeEntitlement? _entitlement;
  late final WardrobeEntitlement _fallbackAccess = WardrobeEntitlement(
    completedUnitIds: const {}, completedStageIds: const {}, completedCourseIds: const {},
  );
  // Survives entitlement rebuilds caused by game-session updates.
  final Set<String> _devPacks = {};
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
    _categoryScrollController.dispose();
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

  List<Map<String, dynamic>> _catalogList(String key) {
    final raw = _catalog[key];
    return raw is List
        ? raw
              .whereType<Map<String, dynamic>>()
              .map(Map<String, dynamic>.from)
              .toList()
        : const [];
  }

  WardrobeEntitlement get _access {
    final access = _entitlement ?? _fallbackAccess;
    _devPacks.forEach(access.unlockPackForDevPreview);
    return access;
  }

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

  /// Mounts are technical meshes, hardcoded badges have their own rows and
  /// locked pack items are only offered through the pack preview.
  bool _isListed(Map<String, dynamic> item) {
    final id = item['id'] as String? ?? '';
    if (id.endsWith('_mount') || _badges.any((badge) => badge['id'] == id)) return false;
    final requirement = _requirement(item);
    return requirement.type != UnlockType.iapPack || _access.isUnlocked(requirement);
  }

  String _hint(UnlockRequirement req) {
    const labels = {
      'indoor_basics':'Indoor-Basics',
      'T1_E03':'Grundprinzipien der LED-Beleuchtung',
      'T1_E04':'Pflanzsubstrat, Topfwahl und Keimung',
      'T1_S3':'Erde und Indoor (Experte)',
      'T3_S3':'Living Soil und Organik (Experte)',
      'T7_S1':'Hydro- und Aero-Technik (Einsteiger)',
      'T7_S3':'Hydro- und Aero-Technik (Experte)',
    };
    final id = req.requiredCourseOrSkillId ?? '';
    return 'Wird freigeschaltet durch Kurs/Skill: ${labels[id] ?? id}';
  }

  CharacterAppearanceProfile _withItem(CharacterAppearanceProfile base, WardrobeSlot slot, String? id) {
    final ids = Map<WardrobeSlot, String>.from(base.selectedItemIds);
    if (id == null) {
      ids.remove(slot);
    } else {
      ids[slot] = id;
    }
    return base.copyWith(
      selectedItemIds: ids,
      chestBadgeId: slot == WardrobeSlot.chestBadge ? id : null,
      clearChestBadge: slot == WardrobeSlot.chestBadge && id == null,
    );
  }

  void _equip(WardrobeSlot slot, String id, {required bool unlocked}) {
    final takeOff = _removableSlots.contains(slot) && _preview.selectedItemIds[slot] == id;
    setState(() {
      if (takeOff) {
        if (_draft.selectedItemIds[slot] == id) _draft = _withItem(_draft, slot, null);
        _preview = _draft;
        _previewOnly = null;
      } else if (unlocked) {
        _draft = _withItem(_draft, slot, id);
        _preview = _draft;
        _previewOnly = null;
      } else {
        _preview = _withItem(_preview, slot, id);
        _previewOnly = id;
      }
    });
  }

  void _selectItem(Map<String, dynamic> item) {
    final slots = WardrobeSlot.values.where((v) => v.name == item['slot']);
    if (slots.isEmpty) return;
    _equip(slots.first, item['id'] as String? ?? '', unlocked: _access.isUnlocked(_requirement(item)));
  }

  UnlockRequirement _badgeRequirement(Map<String, Object> badge) => UnlockRequirement(
    type: UnlockType.values.byName(badge['type']! as String),
    requiredCourseOrSkillId: badge['idReq']! as String,
  );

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
    final selected = Map<WardrobeSlot, String>.from(_draft.selectedItemIds)
      ..remove(WardrobeSlot.accessory);
    for (final slot in [WardrobeSlot.hair,WardrobeSlot.top,WardrobeSlot.bottom,WardrobeSlot.shoes,WardrobeSlot.accessory]) {
      final choices = _catalogList('items').where((item) => item['slot'] == slot.name && _isListed(item) && _access.isUnlocked(_requirement(item))).toList();
      if (choices.isNotEmpty) selected[slot] = choices[random.nextInt(choices.length)]['id'] as String;
    }
    final next = _draft.copyWith(selectedItemIds:selected);
    setState(() { _draft=next; _preview=next; _previewOnly=null; });
  }

  Future<void> _showPack(Map<String, dynamic> pack) async {
    final id = pack['id'] as String? ?? '';
    final price = pack['displayPriceLabel'] as String? ?? 'Preis nicht verfügbar';
    final ids = (pack['items'] as List? ?? const []).whereType<String>().toList();
    final items = _catalogList('items').where((entry) => ids.contains(entry['id'])).toList();
    var tryOn = false;
    await showModalBottomSheet<void>(
      context:context,
      showDragHandle:true,
      isScrollControlled:true,
      builder:(sheetContext) => StatefulBuilder(builder:(context, updateSheet) {
        final unlocked = _access.isUnlocked(UnlockRequirement(type:UnlockType.iapPack,iapPackId:id));
        return SafeArea(child:SingleChildScrollView(
          padding:const EdgeInsets.fromLTRB(20,8,20,24),
          child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Text(pack['name'] as String? ?? 'Outfit-Pack',style:Theme.of(context).textTheme.titleLarge),
            const SizedBox(height:8),
            // l10n-ignore: Wardrobe designer UI string pending ARB extraction
            Text('$price · Optionales Kosmetik-Pack'),
            const SizedBox(height:12),
            // l10n-ignore: Wardrobe designer UI string pending ARB extraction
            const Text('Komplettes Kosmetik-Set · Fairer Festpreis · 0 % Spielvorteile'),
            // l10n-ignore: Wardrobe designer UI string pending ARB extraction
            Text('Enthalten: ${items.map((item) => item['label']).join(', ')}'),
            const SizedBox(height:12),
            FilledButton.icon(
              key:Key('wardrobe-pack-preview-$id'),
              onPressed:(){
                tryOn = true;
                Navigator.of(sheetContext).pop();
              },
              icon:const Icon(Icons.checkroom),
              label:
                // l10n-ignore: Wardrobe designer UI string pending ARB extraction
                const Text('Komplettes Set anprobieren'),
            ),
            if(kDebugMode) SwitchListTile(
              key:Key('wardrobe-pack-dev-unlock-$id'),
              title:
                // l10n-ignore: Wardrobe designer UI string pending ARB extraction
                const Text('Nur im Debug: Test-Freischaltung'),
              value:unlocked,
              onChanged:(value){
                if(value) {
                  _devPacks.add(id);
                } else {
                  _devPacks.remove(id);
                  _access.lockPackForDevPreview(id);
                }
                updateSheet((){});
              },
            ),
            TextButton(onPressed:()=>Navigator.of(sheetContext).pop(),child:
              // l10n-ignore: Wardrobe designer UI string pending ARB extraction
              const Text('Schließen')),
          ]),
        ));
      }),
    );
    if (!mounted) return;
    if (!tryOn) {
      setState(() {});
      return;
    }
    final unlocked = _access.isUnlocked(UnlockRequirement(type:UnlockType.iapPack,iapPackId:id));
    var next = unlocked ? _draft : _preview;
    for (final item in items) {
      final slots = WardrobeSlot.values.where((v) => v.name == item['slot']);
      if (slots.isNotEmpty) next = _withItem(next, slots.first, item['id'] as String);
    }
    setState(() {
      _preview = next;
      if (unlocked) _draft = next;
      _previewOnly = unlocked ? null : id;
    });
  }

  void _save() {
    if (_saving) return;
    setState(()=>_saving=true);
    ref.read(characterAppearanceProvider.notifier).update(_draft);
    widget.onSaved?.call(_draft);
    setState(()=>_saving=false);
    if (widget.onClose case final close?) {
      close();
    } else {
      unawaited(Navigator.of(context).maybePop());
    }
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
    final requirement=_badgeRequirement(badge);
    final unlocked=_access.isUnlocked(requirement);
    final id=badge['id']! as String;
    return ListTile(
      key:Key('wardrobe-badge-$id'),
      selected:_preview.chestBadgeId==id,
      leading:CircleAvatar(child:Icon(badge['icon']! as IconData)),
      title:Text(badge['label']! as String),
      subtitle:Text(unlocked?'Freigeschaltet ★':_hint(requirement)),
      trailing:Icon(unlocked?Icons.star:Icons.school_outlined,color:unlocked?Colors.amber:null),
      onTap:()=>_equip(WardrobeSlot.chestBadge,id,unlocked:unlocked),
    );
  }

  Widget _itemRow(Map<String,dynamic> item) {
    final id=item['id'] as String? ?? '';
    final req=_requirement(item);
    final unlocked=_access.isUnlocked(req);
    final reward=req.type==UnlockType.courseReward||req.type==UnlockType.skillMilestone;
    return ListTile(
      key:Key('wardrobe-item-$id'),
      selected:_preview.selectedItemIds.containsValue(id),
      title:Text(item['label'] as String? ?? id),
      subtitle:unlocked?null:Text(_hint(req)),
      leading:Icon(unlocked?Icons.checkroom:Icons.school_outlined),
      trailing:unlocked&&reward?const Icon(Icons.star,color:Colors.amber):null,
      onTap:()=>_selectItem(item),
    );
  }

  Widget _bodyChip(String label, CharacterBodyType type) => ChoiceChip(
    label:Text(label),
    selected:_preview.bodyType==type,
    onSelected:(_)=>setState(() {
      _preview = _preview.copyWith(bodyType:type);
      _draft = _draft.copyWith(bodyType:type);
    }),
  );

  Widget _facialHairChip(String label, CharacterFacialHair style) => ChoiceChip(
    key: Key('wardrobe-facial-hair-${style.name}'),
    label: Text(label),
    selected: _preview.facialHair == style,
    onSelected: (_) => setState(() {
      _preview = _preview.copyWith(facialHair: style);
      _draft = _draft.copyWith(facialHair: style);
    }),
  );

  Widget _categoryContent() {
    if(_category==0) return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      // l10n-ignore: Wardrobe designer UI string pending ARB extraction
      const Text('Körperbau'),
      Wrap(spacing:8,children:[
        _bodyChip('Männlich',CharacterBodyType.male),
        _bodyChip('Weiblich',CharacterBodyType.female),
      ]),
      const SizedBox(height:12),
        // l10n-ignore: Wardrobe designer UI string pending ARB extraction
        const Text('Hautton'),_palette('skin',_skins),
    ]);
    const slots=[<String>{},{'hair'},{'top'},{'bottom','shoes'},{'accessory','chestBadge','shirtPrint'}];
    final items=_catalogList('items').where((item)=>slots[_category].contains(item['slot'])&&_isListed(item));
    final selectedHair = _preview.selectedItemIds[WardrobeSlot.hair] ?? '';
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      if(_category==1)...[
        // l10n-ignore: Wardrobe designer UI string pending ARB extraction
        const Text('Haar- und Mützenfarbe'),_palette('hair',_colors),
        if (selectedHair.startsWith('hat_')) ...[
          const SizedBox(height: 8),
          // l10n-ignore: Wardrobe designer UI string pending ARB extraction
          const Text('Mützenfarbe'),
          _palette('accent', _colors),
        ],
        const SizedBox(height: 10),
        // l10n-ignore: Wardrobe designer UI string pending ARB extraction
        const Text('Bart'),
        Wrap(spacing: 8, children: [
          // l10n-ignore: Wardrobe designer UI string pending ARB extraction
          _facialHairChip('Kein Bart', CharacterFacialHair.none),
          // l10n-ignore: Wardrobe designer UI string pending ARB extraction
          _facialHairChip('3-Tage-Bart', CharacterFacialHair.stubble),
          // l10n-ignore: Wardrobe designer UI string pending ARB extraction
          _facialHairChip('Vollbart', CharacterFacialHair.beard),
        ]),
      ],
      if(_category==2)...[
        // l10n-ignore: Wardrobe designer UI string pending ARB extraction
        const Text('Oberteilfarbe'),_palette('top',_colors)],
      if(_category==3)...[
        // l10n-ignore: Wardrobe designer UI string pending ARB extraction
        const Text('Hosenfarbe'),_palette('bottom',_colors),
        // l10n-ignore: Wardrobe designer UI string pending ARB extraction
        const Text('Schuhfarbe'),_palette('shoes',_colors)],
      if(_category==4)...[
        // l10n-ignore: Wardrobe designer UI string pending ARB extraction
        const Text('Akzentfarbe'),_palette('accent',_colors),
        const Padding(padding:EdgeInsets.only(top:12),child:
          // l10n-ignore: Wardrobe designer UI string pending ARB extraction
          Text('Akademie-Abzeichen')),
        for(final badge in _badges) _badgeRow(badge),
      ],
      for(final item in items) _itemRow(item),
    ]);
  }

  Widget _packsSection() => Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const Divider(height:24),
    // l10n-ignore: Wardrobe designer UI string pending ARB extraction
    const Text('OPTIONALE OUTFIT-PACKS',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1)),
    for(final pack in _catalogList('packs')) ListTile(
      key:Key('wardrobe-pack-${pack['id']}'),
      leading:const Icon(Icons.local_offer_outlined),
      title:Text(pack['name'] as String? ?? 'Outfit-Pack'),
      subtitle:
        // l10n-ignore: Wardrobe designer UI string pending ARB extraction
        Text('${pack['displayPriceLabel'] ?? 'Preis nicht verfügbar'} · Kosmetik · 0 % Spielvorteile'),
      trailing:const Icon(Icons.chevron_right),
      onTap:()=>_showPack(pack),
    ),
  ]);

  static const _animationLabels = <String, String>{
    'idle': 'Idle',
    'walk': 'Gehen',
    'run': 'Laufen',
    'inspect': 'Untersuchen',
    'wave': 'Winken',
    'water_plant': 'Gießen',
    'harvest': 'Ernten',
    'celebrate': 'Jubeln',
    'idle_talking': 'Reden',
    'walk_formal': 'Schlendern',
    'jog': 'Joggen',
    'sit_idle': 'Sitzen',
    'sit_talking': 'Sitz-Talk',
    'crouch_idle': 'Hocken',
    'crouch_walk': 'Schleichen',
    'interact': 'Interagieren',
    'pickup_table': 'Aufheben',
    'fixing_kneeling': 'Knien',
    'push': 'Schieben',
    'dance': 'Tanzen',
    'jump_loop': 'Springen',
    'driving': 'Fahren',
  };

  List<Widget> _animationChips() => [
    for (final entry in _animationLabels.entries)
      ChoiceChip(
        key: Key('wardrobe-animation-${entry.key}'),
        // l10n-ignore: Wardrobe animation chip label pending ARB extraction
        label: Text(entry.value),
        selected: _action == entry.key,
        onSelected: (_) => _playAction(entry.key),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final async=ref.watch(wardrobeEntitlementProvider);
    _entitlement=async.value ?? _entitlement;
    final scheme=Theme.of(context).colorScheme;
    final shape=RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:scheme.outline,width:2));
    return Scaffold(
      backgroundColor:Theme.of(context).scaffoldBackgroundColor,
      appBar:AppBar(
        title:
          // l10n-ignore: Wardrobe designer UI string pending ARB extraction
          const Text('Charakter-Designer & Kleiderschrank'),
        leading:IconButton(onPressed:widget.onClose??()=>Navigator.of(context).maybePop(),icon:const Icon(Icons.arrow_back)),
        actions:[TextButton.icon(key:const Key('wardrobe-random-look'),onPressed:_randomLook,icon:const Icon(Icons.shuffle),label:
          // l10n-ignore: Wardrobe designer UI string pending ARB extraction
          const Text('Zufalls-Look'))],
      ),
      body:_loading?const Center(child:CircularProgressIndicator()):LayoutBuilder(builder:(context,constraints){
        // Short landscape phones keep the stage visible with one chip row.
        final compact=constraints.maxHeight<480;
        return Padding(
          padding:const EdgeInsets.all(12),
          child:Row(children:[
            Expanded(flex:5,child:Card(color:scheme.surface,shape:shape,child:Column(children:[
              Expanded(child:GestureDetector(
                key:const Key('wardrobe-character-stage'),
                behavior:HitTestBehavior.opaque,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(spacing: 4, children: _animationChips()),
                ),
              ),
              if(_previewOnly!=null) const Padding(padding:EdgeInsets.all(4),child:
                // l10n-ignore: Wardrobe designer UI string pending ARB extraction
                Text('Nur Vorschau – nicht gespeichert')),
              Padding(padding:EdgeInsets.all(compact?4:12),child:SizedBox(width:double.infinity,child:FilledButton(
                key:const Key('wardrobe-save'),onPressed:_saving?null:_save,
                child:Text(_saving?'Speichert …':'Speichern / Weiter'),
              ))),
            ]))),
            const SizedBox(width:12),
            Expanded(flex:6,child:Card(color:scheme.surface,shape:shape,child:Column(children:[
              Scrollbar(
                controller: _categoryScrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _categoryScrollController,
                  scrollDirection: Axis.horizontal,
                  child: Row(children:[
                for(var i=0;i<_categories.length;i++) Padding(
                  padding:const EdgeInsets.symmetric(horizontal:3,vertical:8),
                  child:ChoiceChip(key:Key('wardrobe-category-$i'),label:Text(_categories[i]),selected:_category==i,onSelected:(_)=>setState(()=>_category=i)),
                ),
                  ]),
                ),
              ),
              Expanded(child:ListView(padding:const EdgeInsets.fromLTRB(12,4,12,12),children:[_categoryContent(),_packsSection()])),
            ]))),
          ]),
        );
      }),
    );
  }
}
// dart format on
