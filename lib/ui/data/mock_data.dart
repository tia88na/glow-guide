import '../../models/look.dart';
import '../l10n/glow_strings.dart';
import 'look_history.dart';

// Stand-in data until the camera and analysis side is connected.

/// What the scan screen shows until the analysis code produces the real one.
/// Matches the "face and skin analysis" frame of the design canvas.
const mockFaceProfile = FaceProfile(
  faceShape: FaceShape.longOval,
  eyeShape: EyeShape.almond,
  skinType: SkinType.combination,
  undertone: Undertone.warm,
);

/// The user's products, after the "my products" frame of the design canvas.
/// Names and shades are what the user typed, so they are in the user's
/// language: one set for each, so the developer menu reads in one language.
///
/// There is deliberately no highlighter, so the Clean Girl look shows how a
/// step the user has no product for is skipped.
List<UserProduct> mockProducts(GlowLanguage language) {
  String t(String tr, String en) => language == GlowLanguage.tr ? tr : en;
  return [
    UserProduct(
      id: 'p-foundation',
      name: t('Fondöten', 'Foundation'),
      category: ProductCategory.foundation,
      form: ProductForm.liquid,
      shade: 'W2',
      swatchColor: 0xFFE9CDB9,
    ),
    UserProduct(
      id: 'p-concealer',
      name: t('Kapatıcı', 'Concealer'),
      category: ProductCategory.concealer,
      form: ProductForm.liquid,
      shade: t('W2 · yarı mat', 'W2 · semi-matte'),
      swatchColor: 0xFFEFDDD5,
    ),
    UserProduct(
      id: 'p-bronzer',
      name: 'Bronzer',
      category: ProductCategory.bronzer,
      form: ProductForm.powder,
      shade: t('Soğuk ton', 'Cool tone'),
      swatchColor: 0xFFD9BBA9,
    ),
    UserProduct(
      id: 'p-blush',
      name: t('Allık', 'Blush'),
      category: ProductCategory.blush,
      form: ProductForm.cream,
      shade: t('Soğuk pembe', 'Cool pink'),
      swatchColor: 0xFFCF8F96,
    ),
    UserProduct(
      id: 'p-brow',
      name: t('Kaş kalemi', 'Brow pencil'),
      category: ProductCategory.browPencil,
      form: ProductForm.pencil,
      shade: t('Açık kahve', 'Light brown'),
      swatchColor: 0xFF8A6A58,
    ),
    UserProduct(
      id: 'p-liner',
      name: 'Eyeliner',
      category: ProductCategory.eyeliner,
      form: ProductForm.pencil,
      shade: t('Siyah', 'Black'),
      swatchColor: 0xFF2C2226,
    ),
    UserProduct(
      id: 'p-mascara',
      name: t('Maskara', 'Mascara'),
      category: ProductCategory.mascara,
      form: ProductForm.liquid,
      shade: t('Siyah', 'Black'),
      swatchColor: 0xFF1E1A1B,
    ),
    UserProduct(
      id: 'p-balm',
      name: t('Dudak balmı', 'Lip balm'),
      category: ProductCategory.lipBalm,
      form: ProductForm.stick,
      shade: t('Renksiz', 'Clear'),
    ),
  ];
}

/// Looks shown next to the bundled ones (only Clean Girl so far), so the
/// home screen's grid has something to show. Chosen against [mockProducts]:
/// Messy Look needs nothing more, Smokey Eye needs an eyeshadow, and the
/// red lip needs a lipstick and a lip liner.
///
/// To be replaced by JSON files under assets/looks/ once the content is
/// written.
List<Look> mockExtraLooks(GlowLanguage language) {
  String t(String tr, String en) => language == GlowLanguage.tr ? tr : en;
  return [
    Look(
      id: 'messy_look',
      name: 'Messy Look',
      description: t(
        'Dağınık eyeliner, bronz yanaklar; özenli ama zahmetsiz.',
        'Smudged liner, bronzed cheeks; put-together but effortless.',
      ),
      accentColor: 0xFFE9DDD0,
      steps: [
        LookStep(
          id: 'base',
          title: t('İnce fondöten', 'Sheer foundation'),
          instruction: t(
            'Fondöteni yüzün ortasından dışa doğru ince bir kat yay.',
            'Spread a thin layer of foundation from the center of your face '
                'outward.',
          ),
          zones: [ZoneId.wholeFace],
          category: ProductCategory.foundation,
          estimatedSeconds: 60,
        ),
        LookStep(
          id: 'conceal',
          title: t('Kapatıcı', 'Concealer'),
          instruction: t(
            'Göz altına az miktarda sür, parmak ucuyla tamponla.',
            'Dab a little under your eyes and pat it in with a fingertip.',
          ),
          zones: [ZoneId.underEyeLeft, ZoneId.underEyeRight],
          category: ProductCategory.concealer,
          estimatedSeconds: 45,
        ),
        LookStep(
          id: 'bronzer',
          title: 'Bronzer',
          instruction: t(
            'Elmacık kemiğinin altına ve şakaklara hafifçe sür.',
            'Sweep it lightly under your cheekbones and onto your temples.',
          ),
          zones: [
            ZoneId.cheekboneLeft,
            ZoneId.cheekboneRight,
            ZoneId.templeLeft,
            ZoneId.templeRight,
          ],
          category: ProductCategory.bronzer,
          estimatedSeconds: 75,
        ),
        LookStep(
          id: 'blush',
          title: t('Krem allık', 'Cream blush'),
          instruction: t(
            'Yanakların en dolgun yerine sür, şakağa doğru dağıt.',
            'Apply it to the fullest part of your cheeks and blend up toward '
                'your temples.',
          ),
          zones: [ZoneId.cheekLeft, ZoneId.cheekRight],
          category: ProductCategory.blush,
          preferredForm: ProductForm.cream,
          estimatedSeconds: 40,
        ),
        LookStep(
          id: 'smudge',
          title: t('Dağınık eyeliner', 'Smudged liner'),
          instruction: t(
            'Kirpik dibine kalemle çiz, sonra parmakla dağıt.',
            'Draw along your lash line with the pencil, then smudge it with a '
                'finger.',
          ),
          zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
          category: ProductCategory.eyeliner,
          preferredForm: ProductForm.pencil,
          estimatedSeconds: 120,
        ),
        LookStep(
          id: 'mascara',
          title: t('Maskara', 'Mascara'),
          instruction: t(
            'Kirpik dibinden uca doğru tek kat sür.',
            'Apply one coat from root to tip.',
          ),
          zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
          category: ProductCategory.mascara,
          estimatedSeconds: 60,
        ),
      ],
    ),
    Look(
      id: 'smokey_eye',
      name: 'Smokey Eye',
      description: t(
        'Koyu, dumanlı gözler ve sade dudaklar.',
        'Dark, smoky eyes and bare lips.',
      ),
      difficulty: LookDifficulty.medium,
      accentColor: 0xFFDDD5D9,
      steps: [
        LookStep(
          id: 'base',
          title: t('Fondöten', 'Foundation'),
          instruction: t(
            'İnce bir kat fondötenle cildi eşitle.',
            'Even out your skin with a thin layer of foundation.',
          ),
          zones: [ZoneId.wholeFace],
          category: ProductCategory.foundation,
          estimatedSeconds: 90,
        ),
        LookStep(
          id: 'conceal',
          title: t('Kapatıcı', 'Concealer'),
          instruction: t(
            'Göz altına ve göz kapağına ince bir kat sür; '
                'far kapakta daha iyi tutar.',
            'Apply a thin layer under your eyes and over your lids; it helps '
                'the shadow stay put.',
          ),
          zones: [
            ZoneId.underEyeLeft,
            ZoneId.underEyeRight,
            ZoneId.eyelidLeft,
            ZoneId.eyelidRight,
          ],
          category: ProductCategory.concealer,
          estimatedSeconds: 60,
        ),
        LookStep(
          id: 'transition',
          title: t('Geçiş farı', 'Transition shade'),
          instruction: t(
            'Açık kahve farı göz kapağının kıvrımına sür, '
                'dışa doğru dağıt.',
            'Sweep a light brown shadow into your crease and blend it outward.',
          ),
          zones: [ZoneId.eyelidLeft, ZoneId.eyelidRight],
          category: ProductCategory.eyeshadow,
          preferredForm: ProductForm.powder,
          estimatedSeconds: 180,
        ),
        LookStep(
          id: 'smoke',
          title: t('Koyu far', 'Dark shadow'),
          instruction: t(
            'Koyu farı kirpik dibinden kıvrıma doğru yay, '
                'kenarlarını yumuşat.',
            'Work the dark shadow from your lash line up to the crease, then '
                'soften the edges.',
          ),
          zones: [ZoneId.eyelidLeft, ZoneId.eyelidRight],
          category: ProductCategory.eyeshadow,
          preferredForm: ProductForm.powder,
          estimatedSeconds: 240,
        ),
        LookStep(
          id: 'liner',
          title: 'Eyeliner',
          instruction: t(
            'Kirpik dibine ince bir çizgi çek, dış köşede dağıt.',
            'Draw a thin line along your lash line and smudge it at the outer '
                'corner.',
          ),
          zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
          category: ProductCategory.eyeliner,
          estimatedSeconds: 120,
        ),
        LookStep(
          id: 'mascara',
          title: t('Maskara', 'Mascara'),
          instruction: t(
            'İki kat sür; katlar arasında kurumasını bekle.',
            'Apply two coats, letting the first one dry in between.',
          ),
          zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
          category: ProductCategory.mascara,
          estimatedSeconds: 60,
        ),
        LookStep(
          id: 'lips',
          title: t('Sade dudak', 'Bare lips'),
          instruction: t(
            'Dudaklara renksiz ya da ten rengine yakın balm sür.',
            'Apply a clear or nude balm.',
          ),
          zones: [ZoneId.lips],
          category: ProductCategory.lipBalm,
          estimatedSeconds: 90,
        ),
      ],
    ),
    Look(
      id: 'red_lip',
      name: t('Kırmızı Ruj', 'Red Lip'),
      description: t(
        'Sade bir ten, belirgin kirpik çizgisi ve kırmızı dudak.',
        'Simple skin, a defined lash line and a red lip.',
      ),
      accentColor: 0xFFF2DAD6,
      steps: [
        LookStep(
          id: 'base',
          title: t('Fondöten', 'Foundation'),
          instruction: t(
            'İnce bir kat fondötenle cildi eşitle.',
            'Even out your skin with a thin layer of foundation.',
          ),
          zones: [ZoneId.wholeFace],
          category: ProductCategory.foundation,
          estimatedSeconds: 90,
        ),
        LookStep(
          id: 'conceal',
          title: t('Kapatıcı', 'Concealer'),
          instruction: t(
            'Göz altına ve dudak çevresindeki kızarıklığa sür.',
            'Apply it under your eyes and over any redness around your mouth.',
          ),
          zones: [ZoneId.underEyeLeft, ZoneId.underEyeRight, ZoneId.chin],
          category: ProductCategory.concealer,
          estimatedSeconds: 60,
        ),
        LookStep(
          id: 'brows',
          title: t('Kaşlar', 'Brows'),
          instruction: t(
            'Boşlukları kalemle kısa, ince çizgilerle doldur.',
            'Fill in the gaps with short, fine pencil strokes.',
          ),
          zones: [ZoneId.browLeft, ZoneId.browRight],
          category: ProductCategory.browPencil,
          estimatedSeconds: 60,
        ),
        LookStep(
          id: 'liner',
          title: 'Eyeliner',
          instruction: t(
            'Kirpik dibine ince bir çizgi çek, dış köşeyi '
                'hafifçe yukarı kaldır.',
            'Draw a thin line along your lash line, lifting it slightly at the '
                'outer corner.',
          ),
          zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
          category: ProductCategory.eyeliner,
          estimatedSeconds: 90,
        ),
        LookStep(
          id: 'lip-liner',
          title: t('Dudak kalemi', 'Lip liner'),
          instruction: t(
            'Dudak çizgisini kalemle belirle; köşelerden ortaya '
                'doğru çalış.',
            'Define your lip line with the pencil, working from the corners in '
                'toward the center.',
          ),
          zones: [ZoneId.lips, ZoneId.cupidsBow],
          category: ProductCategory.lipLiner,
          estimatedSeconds: 90,
        ),
        LookStep(
          id: 'lipstick',
          title: t('Kırmızı ruj', 'Red lipstick'),
          instruction: t(
            'Ruju ortadan köşelere sür, kâğıt mendille bastırıp '
                'ikinci kat ekle.',
            'Apply from the center out to the corners, blot with a tissue, '
                'then add a second coat.',
          ),
          zones: [ZoneId.lips],
          category: ProductCategory.lipstick,
          estimatedSeconds: 90,
        ),
      ],
    ),
  ];
}

/// The history after the Yaptıklarım frames of the design canvas, dated
/// back from [now]: Clean Girl three times on the face, quicker each time,
/// its highlighter step skipped; Messy Look once on the mannequin; Smokey
/// Eye left after its fourth step, as the home screen's "Kaldığın yer" has
/// it.
List<LookSession> mockSessions(DateTime now) {
  DateTime daysAgo(int days, int hour, int minute) =>
      DateTime(now.year, now.month, now.day - days, hour, minute);
  // A little before now, but today, and never ahead of now.
  final earlier = now.subtract(const Duration(minutes: 40));
  final today = dayOf(earlier) == dayOf(now) ? earlier : dayOf(now);
  return [
    LookSession(
      lookId: 'clean_girl',
      at: daysAgo(8, 21, 10),
      stepSeconds: const [180, 120, 90, 90, null, 120, 180, 60],
    ),
    LookSession(
      lookId: 'smokey_eye',
      at: daysAgo(6, 19, 30),
      onFace: false,
      finished: false,
      stepSeconds: const [300, 300, null, null],
    ),
    LookSession(
      lookId: 'clean_girl',
      at: daysAgo(3, 8, 5),
      stepSeconds: const [150, 90, 90, 60, null, 120, 150, 60],
    ),
    LookSession(
      lookId: 'messy_look',
      at: daysAgo(1, 20, 15),
      onFace: false,
      stepSeconds: const [60, 45, 75, 40, 140, 60],
    ),
    LookSession(
      lookId: 'clean_girl',
      at: today,
      stepSeconds: const [120, 60, 60, 60, null, 90, 120, 30],
    ),
  ];
}

/// The looks the user saved, by id, the last saved first. Red Lip, saved
/// first, is the one the history suggests: the user has not tried it.
const mockSavedLooks = ['messy_look', 'clean_girl', 'smokey_eye', 'red_lip'];
