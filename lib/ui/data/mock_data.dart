import '../../models/look.dart';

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
///
/// There is deliberately no highlighter, so the Clean Girl look shows how a
/// step the user has no product for is skipped.
const mockProducts = <UserProduct>[
  UserProduct(
    id: 'p-foundation',
    name: 'Fondöten',
    category: ProductCategory.foundation,
    form: ProductForm.liquid,
    shade: 'W2',
    swatchColor: 0xFFE9CDB9,
  ),
  UserProduct(
    id: 'p-concealer',
    name: 'Kapatıcı',
    category: ProductCategory.concealer,
    form: ProductForm.liquid,
    shade: 'W2 · yarı mat',
    swatchColor: 0xFFEFDDD5,
  ),
  UserProduct(
    id: 'p-bronzer',
    name: 'Bronzer',
    category: ProductCategory.bronzer,
    form: ProductForm.powder,
    shade: 'Soğuk ton',
    swatchColor: 0xFFD9BBA9,
  ),
  UserProduct(
    id: 'p-blush',
    name: 'Allık',
    category: ProductCategory.blush,
    form: ProductForm.cream,
    shade: 'Soğuk pembe',
    swatchColor: 0xFFCF8F96,
  ),
  UserProduct(
    id: 'p-brow',
    name: 'Kaş kalemi',
    category: ProductCategory.browPencil,
    form: ProductForm.pencil,
    shade: 'Açık kahve',
    swatchColor: 0xFF8A6A58,
  ),
  UserProduct(
    id: 'p-liner',
    name: 'Eyeliner',
    category: ProductCategory.eyeliner,
    form: ProductForm.pencil,
    shade: 'Siyah',
    swatchColor: 0xFF2C2226,
  ),
  UserProduct(
    id: 'p-mascara',
    name: 'Maskara',
    category: ProductCategory.mascara,
    form: ProductForm.liquid,
    shade: 'Siyah',
    swatchColor: 0xFF1E1A1B,
  ),
  UserProduct(
    id: 'p-balm',
    name: 'Dudak balmı',
    category: ProductCategory.lipBalm,
    form: ProductForm.stick,
    shade: 'Renksiz',
  ),
];

/// Looks shown next to the bundled ones (only Clean Girl so far), so the
/// home screen's grid has something to show. Chosen against [mockProducts]:
/// Messy Look needs nothing more, Smokey Eye needs an eyeshadow, and the
/// red lip needs a lipstick and a lip liner.
///
/// To be replaced by JSON files under assets/looks/ once the content is
/// written.
const mockExtraLooks = <Look>[
  Look(
    id: 'messy_look',
    name: 'Messy Look',
    description: 'Dağınık eyeliner, bronz yanaklar; özenli ama zahmetsiz.',
    accentColor: 0xFFE9DDD0,
    steps: [
      LookStep(
        id: 'base',
        title: 'İnce fondöten',
        instruction: 'Fondöteni yüzün ortasından dışa doğru ince bir kat yay.',
        zones: [ZoneId.wholeFace],
        category: ProductCategory.foundation,
        estimatedSeconds: 60,
      ),
      LookStep(
        id: 'conceal',
        title: 'Kapatıcı',
        instruction: 'Göz altına az miktarda sür, parmak ucuyla tamponla.',
        zones: [ZoneId.underEyeLeft, ZoneId.underEyeRight],
        category: ProductCategory.concealer,
        estimatedSeconds: 45,
      ),
      LookStep(
        id: 'bronzer',
        title: 'Bronzer',
        instruction: 'Elmacık kemiğinin altına ve şakaklara hafifçe sür.',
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
        title: 'Krem allık',
        instruction: 'Yanakların en dolgun yerine sür, şakağa doğru dağıt.',
        zones: [ZoneId.cheekLeft, ZoneId.cheekRight],
        category: ProductCategory.blush,
        preferredForm: ProductForm.cream,
        estimatedSeconds: 40,
      ),
      LookStep(
        id: 'smudge',
        title: 'Dağınık eyeliner',
        instruction: 'Kirpik dibine kalemle çiz, sonra parmakla dağıt.',
        zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
        category: ProductCategory.eyeliner,
        preferredForm: ProductForm.pencil,
        estimatedSeconds: 120,
      ),
      LookStep(
        id: 'mascara',
        title: 'Maskara',
        instruction: 'Kirpik dibinden uca doğru tek kat sür.',
        zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
        category: ProductCategory.mascara,
        estimatedSeconds: 60,
      ),
    ],
  ),
  Look(
    id: 'smokey_eye',
    name: 'Smokey Eye',
    description: 'Koyu, dumanlı gözler ve sade dudaklar.',
    difficulty: LookDifficulty.medium,
    accentColor: 0xFFDDD5D9,
    steps: [
      LookStep(
        id: 'base',
        title: 'Fondöten',
        instruction: 'İnce bir kat fondötenle cildi eşitle.',
        zones: [ZoneId.wholeFace],
        category: ProductCategory.foundation,
        estimatedSeconds: 90,
      ),
      LookStep(
        id: 'conceal',
        title: 'Kapatıcı',
        instruction: 'Göz altına ve göz kapağına ince bir kat sür; '
            'far kapakta daha iyi tutar.',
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
        title: 'Geçiş farı',
        instruction: 'Açık kahve farı göz kapağının kıvrımına sür, '
            'dışa doğru dağıt.',
        zones: [ZoneId.eyelidLeft, ZoneId.eyelidRight],
        category: ProductCategory.eyeshadow,
        preferredForm: ProductForm.powder,
        estimatedSeconds: 180,
      ),
      LookStep(
        id: 'smoke',
        title: 'Koyu far',
        instruction: 'Koyu farı kirpik dibinden kıvrıma doğru yay, '
            'kenarlarını yumuşat.',
        zones: [ZoneId.eyelidLeft, ZoneId.eyelidRight],
        category: ProductCategory.eyeshadow,
        preferredForm: ProductForm.powder,
        estimatedSeconds: 240,
      ),
      LookStep(
        id: 'liner',
        title: 'Eyeliner',
        instruction: 'Kirpik dibine ince bir çizgi çek, dış köşede dağıt.',
        zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
        category: ProductCategory.eyeliner,
        estimatedSeconds: 120,
      ),
      LookStep(
        id: 'mascara',
        title: 'Maskara',
        instruction: 'İki kat sür; katlar arasında kurumasını bekle.',
        zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
        category: ProductCategory.mascara,
        estimatedSeconds: 60,
      ),
      LookStep(
        id: 'lips',
        title: 'Sade dudak',
        instruction: 'Dudaklara renksiz ya da ten rengine yakın balm sür.',
        zones: [ZoneId.lips],
        category: ProductCategory.lipBalm,
        estimatedSeconds: 90,
      ),
    ],
  ),
  Look(
    id: 'red_lip',
    name: 'Kırmızı Ruj',
    description: 'Sade bir ten, belirgin kirpik çizgisi ve kırmızı dudak.',
    accentColor: 0xFFF2DAD6,
    steps: [
      LookStep(
        id: 'base',
        title: 'Fondöten',
        instruction: 'İnce bir kat fondötenle cildi eşitle.',
        zones: [ZoneId.wholeFace],
        category: ProductCategory.foundation,
        estimatedSeconds: 90,
      ),
      LookStep(
        id: 'conceal',
        title: 'Kapatıcı',
        instruction: 'Göz altına ve dudak çevresindeki kızarıklığa sür.',
        zones: [ZoneId.underEyeLeft, ZoneId.underEyeRight, ZoneId.chin],
        category: ProductCategory.concealer,
        estimatedSeconds: 60,
      ),
      LookStep(
        id: 'brows',
        title: 'Kaşlar',
        instruction: 'Boşlukları kalemle kısa, ince çizgilerle doldur.',
        zones: [ZoneId.browLeft, ZoneId.browRight],
        category: ProductCategory.browPencil,
        estimatedSeconds: 60,
      ),
      LookStep(
        id: 'liner',
        title: 'Eyeliner',
        instruction: 'Kirpik dibine ince bir çizgi çek, dış köşeyi '
            'hafifçe yukarı kaldır.',
        zones: [ZoneId.lashLineLeft, ZoneId.lashLineRight],
        category: ProductCategory.eyeliner,
        estimatedSeconds: 90,
      ),
      LookStep(
        id: 'lip-liner',
        title: 'Dudak kalemi',
        instruction: 'Dudak çizgisini kalemle belirle; köşelerden ortaya '
            'doğru çalış.',
        zones: [ZoneId.lips, ZoneId.cupidsBow],
        category: ProductCategory.lipLiner,
        estimatedSeconds: 90,
      ),
      LookStep(
        id: 'lipstick',
        title: 'Kırmızı ruj',
        instruction: 'Ruju ortadan köşelere sür, kâğıt mendille bastırıp '
            'ikinci kat ekle.',
        zones: [ZoneId.lips],
        category: ProductCategory.lipstick,
        estimatedSeconds: 90,
      ),
    ],
  ),
];
