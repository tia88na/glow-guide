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
