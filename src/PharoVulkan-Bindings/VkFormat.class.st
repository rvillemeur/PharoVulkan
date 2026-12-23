"
How the bytes of a texel or of a vertex attribute are read. The formats this project uses:

b8g8r8a8Unorm: the colour of the swapchain.
r8g8b8a8Unorm: four bytes a texel, red first, each read as 0 to 1; the order the checker texture writes its bytes in.
r32g32Sfloat and r32g32b32Sfloat: a vertex position in the plane, a position in space or a colour.
d32Sfloat and d16Unorm: the two depth formats a scene chooses between, the second guaranteed by the specification on every device.
"
Class {
	#name : 'VkFormat',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkFormat class >> a1b5g5r5UnormPack16 [
	"VK_FORMAT_A1B5G5R5_UNORM_PACK16"

	^ 1000470000
]

{ #category : 'generated' }
VkFormat class >> a1r5g5b5UnormPack16 [
	"VK_FORMAT_A1R5G5B5_UNORM_PACK16"

	^ 8
]

{ #category : 'generated' }
VkFormat class >> a2b10g10r10SintPack32 [
	"VK_FORMAT_A2B10G10R10_SINT_PACK32"

	^ 69
]

{ #category : 'generated' }
VkFormat class >> a2b10g10r10SnormPack32 [
	"VK_FORMAT_A2B10G10R10_SNORM_PACK32"

	^ 65
]

{ #category : 'generated' }
VkFormat class >> a2b10g10r10SscaledPack32 [
	"VK_FORMAT_A2B10G10R10_SSCALED_PACK32"

	^ 67
]

{ #category : 'generated' }
VkFormat class >> a2b10g10r10UintPack32 [
	"VK_FORMAT_A2B10G10R10_UINT_PACK32"

	^ 68
]

{ #category : 'generated' }
VkFormat class >> a2b10g10r10UnormPack32 [
	"VK_FORMAT_A2B10G10R10_UNORM_PACK32"

	^ 64
]

{ #category : 'generated' }
VkFormat class >> a2b10g10r10UscaledPack32 [
	"VK_FORMAT_A2B10G10R10_USCALED_PACK32"

	^ 66
]

{ #category : 'generated' }
VkFormat class >> a2r10g10b10SintPack32 [
	"VK_FORMAT_A2R10G10B10_SINT_PACK32"

	^ 63
]

{ #category : 'generated' }
VkFormat class >> a2r10g10b10SnormPack32 [
	"VK_FORMAT_A2R10G10B10_SNORM_PACK32"

	^ 59
]

{ #category : 'generated' }
VkFormat class >> a2r10g10b10SscaledPack32 [
	"VK_FORMAT_A2R10G10B10_SSCALED_PACK32"

	^ 61
]

{ #category : 'generated' }
VkFormat class >> a2r10g10b10UintPack32 [
	"VK_FORMAT_A2R10G10B10_UINT_PACK32"

	^ 62
]

{ #category : 'generated' }
VkFormat class >> a2r10g10b10UnormPack32 [
	"VK_FORMAT_A2R10G10B10_UNORM_PACK32"

	^ 58
]

{ #category : 'generated' }
VkFormat class >> a2r10g10b10UscaledPack32 [
	"VK_FORMAT_A2R10G10B10_USCALED_PACK32"

	^ 60
]

{ #category : 'generated' }
VkFormat class >> a4b4g4r4UnormPack16 [
	"VK_FORMAT_A4B4G4R4_UNORM_PACK16"

	^ 1000340001
]

{ #category : 'generated' }
VkFormat class >> a4r4g4b4UnormPack16 [
	"VK_FORMAT_A4R4G4B4_UNORM_PACK16"

	^ 1000340000
]

{ #category : 'generated' }
VkFormat class >> a8Unorm [
	"VK_FORMAT_A8_UNORM"

	^ 1000470001
]

{ #category : 'generated' }
VkFormat class >> a8b8g8r8SintPack32 [
	"VK_FORMAT_A8B8G8R8_SINT_PACK32"

	^ 56
]

{ #category : 'generated' }
VkFormat class >> a8b8g8r8SnormPack32 [
	"VK_FORMAT_A8B8G8R8_SNORM_PACK32"

	^ 52
]

{ #category : 'generated' }
VkFormat class >> a8b8g8r8SrgbPack32 [
	"VK_FORMAT_A8B8G8R8_SRGB_PACK32"

	^ 57
]

{ #category : 'generated' }
VkFormat class >> a8b8g8r8SscaledPack32 [
	"VK_FORMAT_A8B8G8R8_SSCALED_PACK32"

	^ 54
]

{ #category : 'generated' }
VkFormat class >> a8b8g8r8UintPack32 [
	"VK_FORMAT_A8B8G8R8_UINT_PACK32"

	^ 55
]

{ #category : 'generated' }
VkFormat class >> a8b8g8r8UnormPack32 [
	"VK_FORMAT_A8B8G8R8_UNORM_PACK32"

	^ 51
]

{ #category : 'generated' }
VkFormat class >> a8b8g8r8UscaledPack32 [
	"VK_FORMAT_A8B8G8R8_USCALED_PACK32"

	^ 53
]

{ #category : 'generated' }
VkFormat class >> astc10x10SfloatBlock [
	"VK_FORMAT_ASTC_10x10_SFLOAT_BLOCK"

	^ 1000066011
]

{ #category : 'generated' }
VkFormat class >> astc10x10SrgbBlock [
	"VK_FORMAT_ASTC_10x10_SRGB_BLOCK"

	^ 180
]

{ #category : 'generated' }
VkFormat class >> astc10x10UnormBlock [
	"VK_FORMAT_ASTC_10x10_UNORM_BLOCK"

	^ 179
]

{ #category : 'generated' }
VkFormat class >> astc10x5SfloatBlock [
	"VK_FORMAT_ASTC_10x5_SFLOAT_BLOCK"

	^ 1000066008
]

{ #category : 'generated' }
VkFormat class >> astc10x5SrgbBlock [
	"VK_FORMAT_ASTC_10x5_SRGB_BLOCK"

	^ 174
]

{ #category : 'generated' }
VkFormat class >> astc10x5UnormBlock [
	"VK_FORMAT_ASTC_10x5_UNORM_BLOCK"

	^ 173
]

{ #category : 'generated' }
VkFormat class >> astc10x6SfloatBlock [
	"VK_FORMAT_ASTC_10x6_SFLOAT_BLOCK"

	^ 1000066009
]

{ #category : 'generated' }
VkFormat class >> astc10x6SrgbBlock [
	"VK_FORMAT_ASTC_10x6_SRGB_BLOCK"

	^ 176
]

{ #category : 'generated' }
VkFormat class >> astc10x6UnormBlock [
	"VK_FORMAT_ASTC_10x6_UNORM_BLOCK"

	^ 175
]

{ #category : 'generated' }
VkFormat class >> astc10x8SfloatBlock [
	"VK_FORMAT_ASTC_10x8_SFLOAT_BLOCK"

	^ 1000066010
]

{ #category : 'generated' }
VkFormat class >> astc10x8SrgbBlock [
	"VK_FORMAT_ASTC_10x8_SRGB_BLOCK"

	^ 178
]

{ #category : 'generated' }
VkFormat class >> astc10x8UnormBlock [
	"VK_FORMAT_ASTC_10x8_UNORM_BLOCK"

	^ 177
]

{ #category : 'generated' }
VkFormat class >> astc12x10SfloatBlock [
	"VK_FORMAT_ASTC_12x10_SFLOAT_BLOCK"

	^ 1000066012
]

{ #category : 'generated' }
VkFormat class >> astc12x10SrgbBlock [
	"VK_FORMAT_ASTC_12x10_SRGB_BLOCK"

	^ 182
]

{ #category : 'generated' }
VkFormat class >> astc12x10UnormBlock [
	"VK_FORMAT_ASTC_12x10_UNORM_BLOCK"

	^ 181
]

{ #category : 'generated' }
VkFormat class >> astc12x12SfloatBlock [
	"VK_FORMAT_ASTC_12x12_SFLOAT_BLOCK"

	^ 1000066013
]

{ #category : 'generated' }
VkFormat class >> astc12x12SrgbBlock [
	"VK_FORMAT_ASTC_12x12_SRGB_BLOCK"

	^ 184
]

{ #category : 'generated' }
VkFormat class >> astc12x12UnormBlock [
	"VK_FORMAT_ASTC_12x12_UNORM_BLOCK"

	^ 183
]

{ #category : 'generated' }
VkFormat class >> astc3x3x3SfloatBlockEXT [
	"VK_FORMAT_ASTC_3x3x3_SFLOAT_BLOCK_EXT"

	^ 1000288002
]

{ #category : 'generated' }
VkFormat class >> astc3x3x3SrgbBlockEXT [
	"VK_FORMAT_ASTC_3x3x3_SRGB_BLOCK_EXT"

	^ 1000288001
]

{ #category : 'generated' }
VkFormat class >> astc3x3x3UnormBlockEXT [
	"VK_FORMAT_ASTC_3x3x3_UNORM_BLOCK_EXT"

	^ 1000288000
]

{ #category : 'generated' }
VkFormat class >> astc4x3x3SfloatBlockEXT [
	"VK_FORMAT_ASTC_4x3x3_SFLOAT_BLOCK_EXT"

	^ 1000288005
]

{ #category : 'generated' }
VkFormat class >> astc4x3x3SrgbBlockEXT [
	"VK_FORMAT_ASTC_4x3x3_SRGB_BLOCK_EXT"

	^ 1000288004
]

{ #category : 'generated' }
VkFormat class >> astc4x3x3UnormBlockEXT [
	"VK_FORMAT_ASTC_4x3x3_UNORM_BLOCK_EXT"

	^ 1000288003
]

{ #category : 'generated' }
VkFormat class >> astc4x4SfloatBlock [
	"VK_FORMAT_ASTC_4x4_SFLOAT_BLOCK"

	^ 1000066000
]

{ #category : 'generated' }
VkFormat class >> astc4x4SrgbBlock [
	"VK_FORMAT_ASTC_4x4_SRGB_BLOCK"

	^ 158
]

{ #category : 'generated' }
VkFormat class >> astc4x4UnormBlock [
	"VK_FORMAT_ASTC_4x4_UNORM_BLOCK"

	^ 157
]

{ #category : 'generated' }
VkFormat class >> astc4x4x3SfloatBlockEXT [
	"VK_FORMAT_ASTC_4x4x3_SFLOAT_BLOCK_EXT"

	^ 1000288008
]

{ #category : 'generated' }
VkFormat class >> astc4x4x3SrgbBlockEXT [
	"VK_FORMAT_ASTC_4x4x3_SRGB_BLOCK_EXT"

	^ 1000288007
]

{ #category : 'generated' }
VkFormat class >> astc4x4x3UnormBlockEXT [
	"VK_FORMAT_ASTC_4x4x3_UNORM_BLOCK_EXT"

	^ 1000288006
]

{ #category : 'generated' }
VkFormat class >> astc4x4x4SfloatBlockEXT [
	"VK_FORMAT_ASTC_4x4x4_SFLOAT_BLOCK_EXT"

	^ 1000288011
]

{ #category : 'generated' }
VkFormat class >> astc4x4x4SrgbBlockEXT [
	"VK_FORMAT_ASTC_4x4x4_SRGB_BLOCK_EXT"

	^ 1000288010
]

{ #category : 'generated' }
VkFormat class >> astc4x4x4UnormBlockEXT [
	"VK_FORMAT_ASTC_4x4x4_UNORM_BLOCK_EXT"

	^ 1000288009
]

{ #category : 'generated' }
VkFormat class >> astc5x4SfloatBlock [
	"VK_FORMAT_ASTC_5x4_SFLOAT_BLOCK"

	^ 1000066001
]

{ #category : 'generated' }
VkFormat class >> astc5x4SrgbBlock [
	"VK_FORMAT_ASTC_5x4_SRGB_BLOCK"

	^ 160
]

{ #category : 'generated' }
VkFormat class >> astc5x4UnormBlock [
	"VK_FORMAT_ASTC_5x4_UNORM_BLOCK"

	^ 159
]

{ #category : 'generated' }
VkFormat class >> astc5x4x4SfloatBlockEXT [
	"VK_FORMAT_ASTC_5x4x4_SFLOAT_BLOCK_EXT"

	^ 1000288014
]

{ #category : 'generated' }
VkFormat class >> astc5x4x4SrgbBlockEXT [
	"VK_FORMAT_ASTC_5x4x4_SRGB_BLOCK_EXT"

	^ 1000288013
]

{ #category : 'generated' }
VkFormat class >> astc5x4x4UnormBlockEXT [
	"VK_FORMAT_ASTC_5x4x4_UNORM_BLOCK_EXT"

	^ 1000288012
]

{ #category : 'generated' }
VkFormat class >> astc5x5SfloatBlock [
	"VK_FORMAT_ASTC_5x5_SFLOAT_BLOCK"

	^ 1000066002
]

{ #category : 'generated' }
VkFormat class >> astc5x5SrgbBlock [
	"VK_FORMAT_ASTC_5x5_SRGB_BLOCK"

	^ 162
]

{ #category : 'generated' }
VkFormat class >> astc5x5UnormBlock [
	"VK_FORMAT_ASTC_5x5_UNORM_BLOCK"

	^ 161
]

{ #category : 'generated' }
VkFormat class >> astc5x5x4SfloatBlockEXT [
	"VK_FORMAT_ASTC_5x5x4_SFLOAT_BLOCK_EXT"

	^ 1000288017
]

{ #category : 'generated' }
VkFormat class >> astc5x5x4SrgbBlockEXT [
	"VK_FORMAT_ASTC_5x5x4_SRGB_BLOCK_EXT"

	^ 1000288016
]

{ #category : 'generated' }
VkFormat class >> astc5x5x4UnormBlockEXT [
	"VK_FORMAT_ASTC_5x5x4_UNORM_BLOCK_EXT"

	^ 1000288015
]

{ #category : 'generated' }
VkFormat class >> astc5x5x5SfloatBlockEXT [
	"VK_FORMAT_ASTC_5x5x5_SFLOAT_BLOCK_EXT"

	^ 1000288020
]

{ #category : 'generated' }
VkFormat class >> astc5x5x5SrgbBlockEXT [
	"VK_FORMAT_ASTC_5x5x5_SRGB_BLOCK_EXT"

	^ 1000288019
]

{ #category : 'generated' }
VkFormat class >> astc5x5x5UnormBlockEXT [
	"VK_FORMAT_ASTC_5x5x5_UNORM_BLOCK_EXT"

	^ 1000288018
]

{ #category : 'generated' }
VkFormat class >> astc6x5SfloatBlock [
	"VK_FORMAT_ASTC_6x5_SFLOAT_BLOCK"

	^ 1000066003
]

{ #category : 'generated' }
VkFormat class >> astc6x5SrgbBlock [
	"VK_FORMAT_ASTC_6x5_SRGB_BLOCK"

	^ 164
]

{ #category : 'generated' }
VkFormat class >> astc6x5UnormBlock [
	"VK_FORMAT_ASTC_6x5_UNORM_BLOCK"

	^ 163
]

{ #category : 'generated' }
VkFormat class >> astc6x5x5SfloatBlockEXT [
	"VK_FORMAT_ASTC_6x5x5_SFLOAT_BLOCK_EXT"

	^ 1000288023
]

{ #category : 'generated' }
VkFormat class >> astc6x5x5SrgbBlockEXT [
	"VK_FORMAT_ASTC_6x5x5_SRGB_BLOCK_EXT"

	^ 1000288022
]

{ #category : 'generated' }
VkFormat class >> astc6x5x5UnormBlockEXT [
	"VK_FORMAT_ASTC_6x5x5_UNORM_BLOCK_EXT"

	^ 1000288021
]

{ #category : 'generated' }
VkFormat class >> astc6x6SfloatBlock [
	"VK_FORMAT_ASTC_6x6_SFLOAT_BLOCK"

	^ 1000066004
]

{ #category : 'generated' }
VkFormat class >> astc6x6SrgbBlock [
	"VK_FORMAT_ASTC_6x6_SRGB_BLOCK"

	^ 166
]

{ #category : 'generated' }
VkFormat class >> astc6x6UnormBlock [
	"VK_FORMAT_ASTC_6x6_UNORM_BLOCK"

	^ 165
]

{ #category : 'generated' }
VkFormat class >> astc6x6x5SfloatBlockEXT [
	"VK_FORMAT_ASTC_6x6x5_SFLOAT_BLOCK_EXT"

	^ 1000288026
]

{ #category : 'generated' }
VkFormat class >> astc6x6x5SrgbBlockEXT [
	"VK_FORMAT_ASTC_6x6x5_SRGB_BLOCK_EXT"

	^ 1000288025
]

{ #category : 'generated' }
VkFormat class >> astc6x6x5UnormBlockEXT [
	"VK_FORMAT_ASTC_6x6x5_UNORM_BLOCK_EXT"

	^ 1000288024
]

{ #category : 'generated' }
VkFormat class >> astc6x6x6SfloatBlockEXT [
	"VK_FORMAT_ASTC_6x6x6_SFLOAT_BLOCK_EXT"

	^ 1000288029
]

{ #category : 'generated' }
VkFormat class >> astc6x6x6SrgbBlockEXT [
	"VK_FORMAT_ASTC_6x6x6_SRGB_BLOCK_EXT"

	^ 1000288028
]

{ #category : 'generated' }
VkFormat class >> astc6x6x6UnormBlockEXT [
	"VK_FORMAT_ASTC_6x6x6_UNORM_BLOCK_EXT"

	^ 1000288027
]

{ #category : 'generated' }
VkFormat class >> astc8x5SfloatBlock [
	"VK_FORMAT_ASTC_8x5_SFLOAT_BLOCK"

	^ 1000066005
]

{ #category : 'generated' }
VkFormat class >> astc8x5SrgbBlock [
	"VK_FORMAT_ASTC_8x5_SRGB_BLOCK"

	^ 168
]

{ #category : 'generated' }
VkFormat class >> astc8x5UnormBlock [
	"VK_FORMAT_ASTC_8x5_UNORM_BLOCK"

	^ 167
]

{ #category : 'generated' }
VkFormat class >> astc8x6SfloatBlock [
	"VK_FORMAT_ASTC_8x6_SFLOAT_BLOCK"

	^ 1000066006
]

{ #category : 'generated' }
VkFormat class >> astc8x6SrgbBlock [
	"VK_FORMAT_ASTC_8x6_SRGB_BLOCK"

	^ 170
]

{ #category : 'generated' }
VkFormat class >> astc8x6UnormBlock [
	"VK_FORMAT_ASTC_8x6_UNORM_BLOCK"

	^ 169
]

{ #category : 'generated' }
VkFormat class >> astc8x8SfloatBlock [
	"VK_FORMAT_ASTC_8x8_SFLOAT_BLOCK"

	^ 1000066007
]

{ #category : 'generated' }
VkFormat class >> astc8x8SrgbBlock [
	"VK_FORMAT_ASTC_8x8_SRGB_BLOCK"

	^ 172
]

{ #category : 'generated' }
VkFormat class >> astc8x8UnormBlock [
	"VK_FORMAT_ASTC_8x8_UNORM_BLOCK"

	^ 171
]

{ #category : 'generated' }
VkFormat class >> b10g11r11UfloatPack32 [
	"VK_FORMAT_B10G11R11_UFLOAT_PACK32"

	^ 122
]

{ #category : 'generated' }
VkFormat class >> b10x6g10x6r10x6g10x6422Unorm4Pack16 [
	"VK_FORMAT_B10X6G10X6R10X6G10X6_422_UNORM_4PACK16"

	^ 1000156011
]

{ #category : 'generated' }
VkFormat class >> b12x4g12x4r12x4g12x4422Unorm4Pack16 [
	"VK_FORMAT_B12X4G12X4R12X4G12X4_422_UNORM_4PACK16"

	^ 1000156021
]

{ #category : 'generated' }
VkFormat class >> b16g16r16g16422Unorm [
	"VK_FORMAT_B16G16R16G16_422_UNORM"

	^ 1000156028
]

{ #category : 'generated' }
VkFormat class >> b4g4r4a4UnormPack16 [
	"VK_FORMAT_B4G4R4A4_UNORM_PACK16"

	^ 3
]

{ #category : 'generated' }
VkFormat class >> b5g5r5a1UnormPack16 [
	"VK_FORMAT_B5G5R5A1_UNORM_PACK16"

	^ 7
]

{ #category : 'generated' }
VkFormat class >> b5g6r5UnormPack16 [
	"VK_FORMAT_B5G6R5_UNORM_PACK16"

	^ 5
]

{ #category : 'generated' }
VkFormat class >> b8g8r8Sint [
	"VK_FORMAT_B8G8R8_SINT"

	^ 35
]

{ #category : 'generated' }
VkFormat class >> b8g8r8Snorm [
	"VK_FORMAT_B8G8R8_SNORM"

	^ 31
]

{ #category : 'generated' }
VkFormat class >> b8g8r8Srgb [
	"VK_FORMAT_B8G8R8_SRGB"

	^ 36
]

{ #category : 'generated' }
VkFormat class >> b8g8r8Sscaled [
	"VK_FORMAT_B8G8R8_SSCALED"

	^ 33
]

{ #category : 'generated' }
VkFormat class >> b8g8r8Uint [
	"VK_FORMAT_B8G8R8_UINT"

	^ 34
]

{ #category : 'generated' }
VkFormat class >> b8g8r8Unorm [
	"VK_FORMAT_B8G8R8_UNORM"

	^ 30
]

{ #category : 'generated' }
VkFormat class >> b8g8r8Uscaled [
	"VK_FORMAT_B8G8R8_USCALED"

	^ 32
]

{ #category : 'generated' }
VkFormat class >> b8g8r8a8Sint [
	"VK_FORMAT_B8G8R8A8_SINT"

	^ 49
]

{ #category : 'generated' }
VkFormat class >> b8g8r8a8Snorm [
	"VK_FORMAT_B8G8R8A8_SNORM"

	^ 45
]

{ #category : 'generated' }
VkFormat class >> b8g8r8a8Srgb [
	"VK_FORMAT_B8G8R8A8_SRGB"

	^ 50
]

{ #category : 'generated' }
VkFormat class >> b8g8r8a8Sscaled [
	"VK_FORMAT_B8G8R8A8_SSCALED"

	^ 47
]

{ #category : 'generated' }
VkFormat class >> b8g8r8a8Uint [
	"VK_FORMAT_B8G8R8A8_UINT"

	^ 48
]

{ #category : 'generated' }
VkFormat class >> b8g8r8a8Unorm [
	"VK_FORMAT_B8G8R8A8_UNORM"

	^ 44
]

{ #category : 'generated' }
VkFormat class >> b8g8r8a8Uscaled [
	"VK_FORMAT_B8G8R8A8_USCALED"

	^ 46
]

{ #category : 'generated' }
VkFormat class >> b8g8r8g8422Unorm [
	"VK_FORMAT_B8G8R8G8_422_UNORM"

	^ 1000156001
]

{ #category : 'generated' }
VkFormat class >> bc1RgbSrgbBlock [
	"VK_FORMAT_BC1_RGB_SRGB_BLOCK"

	^ 132
]

{ #category : 'generated' }
VkFormat class >> bc1RgbUnormBlock [
	"VK_FORMAT_BC1_RGB_UNORM_BLOCK"

	^ 131
]

{ #category : 'generated' }
VkFormat class >> bc1RgbaSrgbBlock [
	"VK_FORMAT_BC1_RGBA_SRGB_BLOCK"

	^ 134
]

{ #category : 'generated' }
VkFormat class >> bc1RgbaUnormBlock [
	"VK_FORMAT_BC1_RGBA_UNORM_BLOCK"

	^ 133
]

{ #category : 'generated' }
VkFormat class >> bc2SrgbBlock [
	"VK_FORMAT_BC2_SRGB_BLOCK"

	^ 136
]

{ #category : 'generated' }
VkFormat class >> bc2UnormBlock [
	"VK_FORMAT_BC2_UNORM_BLOCK"

	^ 135
]

{ #category : 'generated' }
VkFormat class >> bc3SrgbBlock [
	"VK_FORMAT_BC3_SRGB_BLOCK"

	^ 138
]

{ #category : 'generated' }
VkFormat class >> bc3UnormBlock [
	"VK_FORMAT_BC3_UNORM_BLOCK"

	^ 137
]

{ #category : 'generated' }
VkFormat class >> bc4SnormBlock [
	"VK_FORMAT_BC4_SNORM_BLOCK"

	^ 140
]

{ #category : 'generated' }
VkFormat class >> bc4UnormBlock [
	"VK_FORMAT_BC4_UNORM_BLOCK"

	^ 139
]

{ #category : 'generated' }
VkFormat class >> bc5SnormBlock [
	"VK_FORMAT_BC5_SNORM_BLOCK"

	^ 142
]

{ #category : 'generated' }
VkFormat class >> bc5UnormBlock [
	"VK_FORMAT_BC5_UNORM_BLOCK"

	^ 141
]

{ #category : 'generated' }
VkFormat class >> bc6hSfloatBlock [
	"VK_FORMAT_BC6H_SFLOAT_BLOCK"

	^ 144
]

{ #category : 'generated' }
VkFormat class >> bc6hUfloatBlock [
	"VK_FORMAT_BC6H_UFLOAT_BLOCK"

	^ 143
]

{ #category : 'generated' }
VkFormat class >> bc7SrgbBlock [
	"VK_FORMAT_BC7_SRGB_BLOCK"

	^ 146
]

{ #category : 'generated' }
VkFormat class >> bc7UnormBlock [
	"VK_FORMAT_BC7_UNORM_BLOCK"

	^ 145
]

{ #category : 'generated' }
VkFormat class >> d16Unorm [
	"VK_FORMAT_D16_UNORM"

	^ 124
]

{ #category : 'generated' }
VkFormat class >> d16UnormS8Uint [
	"VK_FORMAT_D16_UNORM_S8_UINT"

	^ 128
]

{ #category : 'generated' }
VkFormat class >> d24UnormS8Uint [
	"VK_FORMAT_D24_UNORM_S8_UINT"

	^ 129
]

{ #category : 'generated' }
VkFormat class >> d32Sfloat [
	"VK_FORMAT_D32_SFLOAT"

	^ 126
]

{ #category : 'generated' }
VkFormat class >> d32SfloatS8Uint [
	"VK_FORMAT_D32_SFLOAT_S8_UINT"

	^ 130
]

{ #category : 'generated' }
VkFormat class >> e5b9g9r9UfloatPack32 [
	"VK_FORMAT_E5B9G9R9_UFLOAT_PACK32"

	^ 123
]

{ #category : 'generated' }
VkFormat class >> eacR11SnormBlock [
	"VK_FORMAT_EAC_R11_SNORM_BLOCK"

	^ 154
]

{ #category : 'generated' }
VkFormat class >> eacR11UnormBlock [
	"VK_FORMAT_EAC_R11_UNORM_BLOCK"

	^ 153
]

{ #category : 'generated' }
VkFormat class >> eacR11g11SnormBlock [
	"VK_FORMAT_EAC_R11G11_SNORM_BLOCK"

	^ 156
]

{ #category : 'generated' }
VkFormat class >> eacR11g11UnormBlock [
	"VK_FORMAT_EAC_R11G11_UNORM_BLOCK"

	^ 155
]

{ #category : 'generated' }
VkFormat class >> etc2R8g8b8SrgbBlock [
	"VK_FORMAT_ETC2_R8G8B8_SRGB_BLOCK"

	^ 148
]

{ #category : 'generated' }
VkFormat class >> etc2R8g8b8UnormBlock [
	"VK_FORMAT_ETC2_R8G8B8_UNORM_BLOCK"

	^ 147
]

{ #category : 'generated' }
VkFormat class >> etc2R8g8b8a1SrgbBlock [
	"VK_FORMAT_ETC2_R8G8B8A1_SRGB_BLOCK"

	^ 150
]

{ #category : 'generated' }
VkFormat class >> etc2R8g8b8a1UnormBlock [
	"VK_FORMAT_ETC2_R8G8B8A1_UNORM_BLOCK"

	^ 149
]

{ #category : 'generated' }
VkFormat class >> etc2R8g8b8a8SrgbBlock [
	"VK_FORMAT_ETC2_R8G8B8A8_SRGB_BLOCK"

	^ 152
]

{ #category : 'generated' }
VkFormat class >> etc2R8g8b8a8UnormBlock [
	"VK_FORMAT_ETC2_R8G8B8A8_UNORM_BLOCK"

	^ 151
]

{ #category : 'generated' }
VkFormat class >> g10x6B10x6R10x63Plane420Unorm3Pack16 [
	"VK_FORMAT_G10X6_B10X6_R10X6_3PLANE_420_UNORM_3PACK16"

	^ 1000156012
]

{ #category : 'generated' }
VkFormat class >> g10x6B10x6R10x63Plane422Unorm3Pack16 [
	"VK_FORMAT_G10X6_B10X6_R10X6_3PLANE_422_UNORM_3PACK16"

	^ 1000156014
]

{ #category : 'generated' }
VkFormat class >> g10x6B10x6R10x63Plane444Unorm3Pack16 [
	"VK_FORMAT_G10X6_B10X6_R10X6_3PLANE_444_UNORM_3PACK16"

	^ 1000156016
]

{ #category : 'generated' }
VkFormat class >> g10x6B10x6r10x62Plane420Unorm3Pack16 [
	"VK_FORMAT_G10X6_B10X6R10X6_2PLANE_420_UNORM_3PACK16"

	^ 1000156013
]

{ #category : 'generated' }
VkFormat class >> g10x6B10x6r10x62Plane422Unorm3Pack16 [
	"VK_FORMAT_G10X6_B10X6R10X6_2PLANE_422_UNORM_3PACK16"

	^ 1000156015
]

{ #category : 'generated' }
VkFormat class >> g10x6B10x6r10x62Plane444Unorm3Pack16 [
	"VK_FORMAT_G10X6_B10X6R10X6_2PLANE_444_UNORM_3PACK16"

	^ 1000330001
]

{ #category : 'generated' }
VkFormat class >> g10x6b10x6g10x6r10x6422Unorm4Pack16 [
	"VK_FORMAT_G10X6B10X6G10X6R10X6_422_UNORM_4PACK16"

	^ 1000156010
]

{ #category : 'generated' }
VkFormat class >> g12x4B12x4R12x43Plane420Unorm3Pack16 [
	"VK_FORMAT_G12X4_B12X4_R12X4_3PLANE_420_UNORM_3PACK16"

	^ 1000156022
]

{ #category : 'generated' }
VkFormat class >> g12x4B12x4R12x43Plane422Unorm3Pack16 [
	"VK_FORMAT_G12X4_B12X4_R12X4_3PLANE_422_UNORM_3PACK16"

	^ 1000156024
]

{ #category : 'generated' }
VkFormat class >> g12x4B12x4R12x43Plane444Unorm3Pack16 [
	"VK_FORMAT_G12X4_B12X4_R12X4_3PLANE_444_UNORM_3PACK16"

	^ 1000156026
]

{ #category : 'generated' }
VkFormat class >> g12x4B12x4r12x42Plane420Unorm3Pack16 [
	"VK_FORMAT_G12X4_B12X4R12X4_2PLANE_420_UNORM_3PACK16"

	^ 1000156023
]

{ #category : 'generated' }
VkFormat class >> g12x4B12x4r12x42Plane422Unorm3Pack16 [
	"VK_FORMAT_G12X4_B12X4R12X4_2PLANE_422_UNORM_3PACK16"

	^ 1000156025
]

{ #category : 'generated' }
VkFormat class >> g12x4B12x4r12x42Plane444Unorm3Pack16 [
	"VK_FORMAT_G12X4_B12X4R12X4_2PLANE_444_UNORM_3PACK16"

	^ 1000330002
]

{ #category : 'generated' }
VkFormat class >> g12x4b12x4g12x4r12x4422Unorm4Pack16 [
	"VK_FORMAT_G12X4B12X4G12X4R12X4_422_UNORM_4PACK16"

	^ 1000156020
]

{ #category : 'generated' }
VkFormat class >> g14x2B14x2r14x22Plane420Unorm3Pack16ARM [
	"VK_FORMAT_G14X2_B14X2R14X2_2PLANE_420_UNORM_3PACK16_ARM"

	^ 1000609012
]

{ #category : 'generated' }
VkFormat class >> g14x2B14x2r14x22Plane422Unorm3Pack16ARM [
	"VK_FORMAT_G14X2_B14X2R14X2_2PLANE_422_UNORM_3PACK16_ARM"

	^ 1000609013
]

{ #category : 'generated' }
VkFormat class >> g16B16R163Plane420Unorm [
	"VK_FORMAT_G16_B16_R16_3PLANE_420_UNORM"

	^ 1000156029
]

{ #category : 'generated' }
VkFormat class >> g16B16R163Plane422Unorm [
	"VK_FORMAT_G16_B16_R16_3PLANE_422_UNORM"

	^ 1000156031
]

{ #category : 'generated' }
VkFormat class >> g16B16R163Plane444Unorm [
	"VK_FORMAT_G16_B16_R16_3PLANE_444_UNORM"

	^ 1000156033
]

{ #category : 'generated' }
VkFormat class >> g16B16r162Plane420Unorm [
	"VK_FORMAT_G16_B16R16_2PLANE_420_UNORM"

	^ 1000156030
]

{ #category : 'generated' }
VkFormat class >> g16B16r162Plane422Unorm [
	"VK_FORMAT_G16_B16R16_2PLANE_422_UNORM"

	^ 1000156032
]

{ #category : 'generated' }
VkFormat class >> g16B16r162Plane444Unorm [
	"VK_FORMAT_G16_B16R16_2PLANE_444_UNORM"

	^ 1000330003
]

{ #category : 'generated' }
VkFormat class >> g16b16g16r16422Unorm [
	"VK_FORMAT_G16B16G16R16_422_UNORM"

	^ 1000156027
]

{ #category : 'generated' }
VkFormat class >> g8B8R83Plane420Unorm [
	"VK_FORMAT_G8_B8_R8_3PLANE_420_UNORM"

	^ 1000156002
]

{ #category : 'generated' }
VkFormat class >> g8B8R83Plane422Unorm [
	"VK_FORMAT_G8_B8_R8_3PLANE_422_UNORM"

	^ 1000156004
]

{ #category : 'generated' }
VkFormat class >> g8B8R83Plane444Unorm [
	"VK_FORMAT_G8_B8_R8_3PLANE_444_UNORM"

	^ 1000156006
]

{ #category : 'generated' }
VkFormat class >> g8B8r82Plane420Unorm [
	"VK_FORMAT_G8_B8R8_2PLANE_420_UNORM"

	^ 1000156003
]

{ #category : 'generated' }
VkFormat class >> g8B8r82Plane422Unorm [
	"VK_FORMAT_G8_B8R8_2PLANE_422_UNORM"

	^ 1000156005
]

{ #category : 'generated' }
VkFormat class >> g8B8r82Plane444Unorm [
	"VK_FORMAT_G8_B8R8_2PLANE_444_UNORM"

	^ 1000330000
]

{ #category : 'generated' }
VkFormat class >> g8b8g8r8422Unorm [
	"VK_FORMAT_G8B8G8R8_422_UNORM"

	^ 1000156000
]

{ #category : 'generated' }
VkFormat class >> pvrtc12BppSrgbBlockIMG [
	"VK_FORMAT_PVRTC1_2BPP_SRGB_BLOCK_IMG"

	^ 1000054004
]

{ #category : 'generated' }
VkFormat class >> pvrtc12BppUnormBlockIMG [
	"VK_FORMAT_PVRTC1_2BPP_UNORM_BLOCK_IMG"

	^ 1000054000
]

{ #category : 'generated' }
VkFormat class >> pvrtc14BppSrgbBlockIMG [
	"VK_FORMAT_PVRTC1_4BPP_SRGB_BLOCK_IMG"

	^ 1000054005
]

{ #category : 'generated' }
VkFormat class >> pvrtc14BppUnormBlockIMG [
	"VK_FORMAT_PVRTC1_4BPP_UNORM_BLOCK_IMG"

	^ 1000054001
]

{ #category : 'generated' }
VkFormat class >> pvrtc22BppSrgbBlockIMG [
	"VK_FORMAT_PVRTC2_2BPP_SRGB_BLOCK_IMG"

	^ 1000054006
]

{ #category : 'generated' }
VkFormat class >> pvrtc22BppUnormBlockIMG [
	"VK_FORMAT_PVRTC2_2BPP_UNORM_BLOCK_IMG"

	^ 1000054002
]

{ #category : 'generated' }
VkFormat class >> pvrtc24BppSrgbBlockIMG [
	"VK_FORMAT_PVRTC2_4BPP_SRGB_BLOCK_IMG"

	^ 1000054007
]

{ #category : 'generated' }
VkFormat class >> pvrtc24BppUnormBlockIMG [
	"VK_FORMAT_PVRTC2_4BPP_UNORM_BLOCK_IMG"

	^ 1000054003
]

{ #category : 'generated' }
VkFormat class >> r10x6UintPack16ARM [
	"VK_FORMAT_R10X6_UINT_PACK16_ARM"

	^ 1000609000
]

{ #category : 'generated' }
VkFormat class >> r10x6UnormPack16 [
	"VK_FORMAT_R10X6_UNORM_PACK16"

	^ 1000156007
]

{ #category : 'generated' }
VkFormat class >> r10x6g10x6Uint2Pack16ARM [
	"VK_FORMAT_R10X6G10X6_UINT_2PACK16_ARM"

	^ 1000609001
]

{ #category : 'generated' }
VkFormat class >> r10x6g10x6Unorm2Pack16 [
	"VK_FORMAT_R10X6G10X6_UNORM_2PACK16"

	^ 1000156008
]

{ #category : 'generated' }
VkFormat class >> r10x6g10x6b10x6a10x6Uint4Pack16ARM [
	"VK_FORMAT_R10X6G10X6B10X6A10X6_UINT_4PACK16_ARM"

	^ 1000609002
]

{ #category : 'generated' }
VkFormat class >> r10x6g10x6b10x6a10x6Unorm4Pack16 [
	"VK_FORMAT_R10X6G10X6B10X6A10X6_UNORM_4PACK16"

	^ 1000156009
]

{ #category : 'generated' }
VkFormat class >> r12x4UintPack16ARM [
	"VK_FORMAT_R12X4_UINT_PACK16_ARM"

	^ 1000609003
]

{ #category : 'generated' }
VkFormat class >> r12x4UnormPack16 [
	"VK_FORMAT_R12X4_UNORM_PACK16"

	^ 1000156017
]

{ #category : 'generated' }
VkFormat class >> r12x4g12x4Uint2Pack16ARM [
	"VK_FORMAT_R12X4G12X4_UINT_2PACK16_ARM"

	^ 1000609004
]

{ #category : 'generated' }
VkFormat class >> r12x4g12x4Unorm2Pack16 [
	"VK_FORMAT_R12X4G12X4_UNORM_2PACK16"

	^ 1000156018
]

{ #category : 'generated' }
VkFormat class >> r12x4g12x4b12x4a12x4Uint4Pack16ARM [
	"VK_FORMAT_R12X4G12X4B12X4A12X4_UINT_4PACK16_ARM"

	^ 1000609005
]

{ #category : 'generated' }
VkFormat class >> r12x4g12x4b12x4a12x4Unorm4Pack16 [
	"VK_FORMAT_R12X4G12X4B12X4A12X4_UNORM_4PACK16"

	^ 1000156019
]

{ #category : 'generated' }
VkFormat class >> r14x2UintPack16ARM [
	"VK_FORMAT_R14X2_UINT_PACK16_ARM"

	^ 1000609006
]

{ #category : 'generated' }
VkFormat class >> r14x2UnormPack16ARM [
	"VK_FORMAT_R14X2_UNORM_PACK16_ARM"

	^ 1000609009
]

{ #category : 'generated' }
VkFormat class >> r14x2g14x2Uint2Pack16ARM [
	"VK_FORMAT_R14X2G14X2_UINT_2PACK16_ARM"

	^ 1000609007
]

{ #category : 'generated' }
VkFormat class >> r14x2g14x2Unorm2Pack16ARM [
	"VK_FORMAT_R14X2G14X2_UNORM_2PACK16_ARM"

	^ 1000609010
]

{ #category : 'generated' }
VkFormat class >> r14x2g14x2b14x2a14x2Uint4Pack16ARM [
	"VK_FORMAT_R14X2G14X2B14X2A14X2_UINT_4PACK16_ARM"

	^ 1000609008
]

{ #category : 'generated' }
VkFormat class >> r14x2g14x2b14x2a14x2Unorm4Pack16ARM [
	"VK_FORMAT_R14X2G14X2B14X2A14X2_UNORM_4PACK16_ARM"

	^ 1000609011
]

{ #category : 'generated' }
VkFormat class >> r16Sfloat [
	"VK_FORMAT_R16_SFLOAT"

	^ 76
]

{ #category : 'generated' }
VkFormat class >> r16SfloatFpencodingBfloat16ARM [
	"VK_FORMAT_R16_SFLOAT_FPENCODING_BFLOAT16_ARM"

	^ 1000460001
]

{ #category : 'generated' }
VkFormat class >> r16Sint [
	"VK_FORMAT_R16_SINT"

	^ 75
]

{ #category : 'generated' }
VkFormat class >> r16Snorm [
	"VK_FORMAT_R16_SNORM"

	^ 71
]

{ #category : 'generated' }
VkFormat class >> r16Sscaled [
	"VK_FORMAT_R16_SSCALED"

	^ 73
]

{ #category : 'generated' }
VkFormat class >> r16Uint [
	"VK_FORMAT_R16_UINT"

	^ 74
]

{ #category : 'generated' }
VkFormat class >> r16Unorm [
	"VK_FORMAT_R16_UNORM"

	^ 70
]

{ #category : 'generated' }
VkFormat class >> r16Uscaled [
	"VK_FORMAT_R16_USCALED"

	^ 72
]

{ #category : 'generated' }
VkFormat class >> r16g16Sfixed5NV [
	"VK_FORMAT_R16G16_SFIXED5_NV"

	^ 1000464000
]

{ #category : 'generated' }
VkFormat class >> r16g16Sfloat [
	"VK_FORMAT_R16G16_SFLOAT"

	^ 83
]

{ #category : 'generated' }
VkFormat class >> r16g16Sint [
	"VK_FORMAT_R16G16_SINT"

	^ 82
]

{ #category : 'generated' }
VkFormat class >> r16g16Snorm [
	"VK_FORMAT_R16G16_SNORM"

	^ 78
]

{ #category : 'generated' }
VkFormat class >> r16g16Sscaled [
	"VK_FORMAT_R16G16_SSCALED"

	^ 80
]

{ #category : 'generated' }
VkFormat class >> r16g16Uint [
	"VK_FORMAT_R16G16_UINT"

	^ 81
]

{ #category : 'generated' }
VkFormat class >> r16g16Unorm [
	"VK_FORMAT_R16G16_UNORM"

	^ 77
]

{ #category : 'generated' }
VkFormat class >> r16g16Uscaled [
	"VK_FORMAT_R16G16_USCALED"

	^ 79
]

{ #category : 'generated' }
VkFormat class >> r16g16b16Sfloat [
	"VK_FORMAT_R16G16B16_SFLOAT"

	^ 90
]

{ #category : 'generated' }
VkFormat class >> r16g16b16Sint [
	"VK_FORMAT_R16G16B16_SINT"

	^ 89
]

{ #category : 'generated' }
VkFormat class >> r16g16b16Snorm [
	"VK_FORMAT_R16G16B16_SNORM"

	^ 85
]

{ #category : 'generated' }
VkFormat class >> r16g16b16Sscaled [
	"VK_FORMAT_R16G16B16_SSCALED"

	^ 87
]

{ #category : 'generated' }
VkFormat class >> r16g16b16Uint [
	"VK_FORMAT_R16G16B16_UINT"

	^ 88
]

{ #category : 'generated' }
VkFormat class >> r16g16b16Unorm [
	"VK_FORMAT_R16G16B16_UNORM"

	^ 84
]

{ #category : 'generated' }
VkFormat class >> r16g16b16Uscaled [
	"VK_FORMAT_R16G16B16_USCALED"

	^ 86
]

{ #category : 'generated' }
VkFormat class >> r16g16b16a16Sfloat [
	"VK_FORMAT_R16G16B16A16_SFLOAT"

	^ 97
]

{ #category : 'generated' }
VkFormat class >> r16g16b16a16Sint [
	"VK_FORMAT_R16G16B16A16_SINT"

	^ 96
]

{ #category : 'generated' }
VkFormat class >> r16g16b16a16Snorm [
	"VK_FORMAT_R16G16B16A16_SNORM"

	^ 92
]

{ #category : 'generated' }
VkFormat class >> r16g16b16a16Sscaled [
	"VK_FORMAT_R16G16B16A16_SSCALED"

	^ 94
]

{ #category : 'generated' }
VkFormat class >> r16g16b16a16Uint [
	"VK_FORMAT_R16G16B16A16_UINT"

	^ 95
]

{ #category : 'generated' }
VkFormat class >> r16g16b16a16Unorm [
	"VK_FORMAT_R16G16B16A16_UNORM"

	^ 91
]

{ #category : 'generated' }
VkFormat class >> r16g16b16a16Uscaled [
	"VK_FORMAT_R16G16B16A16_USCALED"

	^ 93
]

{ #category : 'generated' }
VkFormat class >> r32Sfloat [
	"VK_FORMAT_R32_SFLOAT"

	^ 100
]

{ #category : 'generated' }
VkFormat class >> r32Sint [
	"VK_FORMAT_R32_SINT"

	^ 99
]

{ #category : 'generated' }
VkFormat class >> r32Uint [
	"VK_FORMAT_R32_UINT"

	^ 98
]

{ #category : 'generated' }
VkFormat class >> r32g32Sfloat [
	"VK_FORMAT_R32G32_SFLOAT"

	^ 103
]

{ #category : 'generated' }
VkFormat class >> r32g32Sint [
	"VK_FORMAT_R32G32_SINT"

	^ 102
]

{ #category : 'generated' }
VkFormat class >> r32g32Uint [
	"VK_FORMAT_R32G32_UINT"

	^ 101
]

{ #category : 'generated' }
VkFormat class >> r32g32b32Sfloat [
	"VK_FORMAT_R32G32B32_SFLOAT"

	^ 106
]

{ #category : 'generated' }
VkFormat class >> r32g32b32Sint [
	"VK_FORMAT_R32G32B32_SINT"

	^ 105
]

{ #category : 'generated' }
VkFormat class >> r32g32b32Uint [
	"VK_FORMAT_R32G32B32_UINT"

	^ 104
]

{ #category : 'generated' }
VkFormat class >> r32g32b32a32Sfloat [
	"VK_FORMAT_R32G32B32A32_SFLOAT"

	^ 109
]

{ #category : 'generated' }
VkFormat class >> r32g32b32a32Sint [
	"VK_FORMAT_R32G32B32A32_SINT"

	^ 108
]

{ #category : 'generated' }
VkFormat class >> r32g32b32a32Uint [
	"VK_FORMAT_R32G32B32A32_UINT"

	^ 107
]

{ #category : 'generated' }
VkFormat class >> r4g4UnormPack8 [
	"VK_FORMAT_R4G4_UNORM_PACK8"

	^ 1
]

{ #category : 'generated' }
VkFormat class >> r4g4b4a4UnormPack16 [
	"VK_FORMAT_R4G4B4A4_UNORM_PACK16"

	^ 2
]

{ #category : 'generated' }
VkFormat class >> r5g5b5a1UnormPack16 [
	"VK_FORMAT_R5G5B5A1_UNORM_PACK16"

	^ 6
]

{ #category : 'generated' }
VkFormat class >> r5g6b5UnormPack16 [
	"VK_FORMAT_R5G6B5_UNORM_PACK16"

	^ 4
]

{ #category : 'generated' }
VkFormat class >> r64Sfloat [
	"VK_FORMAT_R64_SFLOAT"

	^ 112
]

{ #category : 'generated' }
VkFormat class >> r64Sint [
	"VK_FORMAT_R64_SINT"

	^ 111
]

{ #category : 'generated' }
VkFormat class >> r64Uint [
	"VK_FORMAT_R64_UINT"

	^ 110
]

{ #category : 'generated' }
VkFormat class >> r64g64Sfloat [
	"VK_FORMAT_R64G64_SFLOAT"

	^ 115
]

{ #category : 'generated' }
VkFormat class >> r64g64Sint [
	"VK_FORMAT_R64G64_SINT"

	^ 114
]

{ #category : 'generated' }
VkFormat class >> r64g64Uint [
	"VK_FORMAT_R64G64_UINT"

	^ 113
]

{ #category : 'generated' }
VkFormat class >> r64g64b64Sfloat [
	"VK_FORMAT_R64G64B64_SFLOAT"

	^ 118
]

{ #category : 'generated' }
VkFormat class >> r64g64b64Sint [
	"VK_FORMAT_R64G64B64_SINT"

	^ 117
]

{ #category : 'generated' }
VkFormat class >> r64g64b64Uint [
	"VK_FORMAT_R64G64B64_UINT"

	^ 116
]

{ #category : 'generated' }
VkFormat class >> r64g64b64a64Sfloat [
	"VK_FORMAT_R64G64B64A64_SFLOAT"

	^ 121
]

{ #category : 'generated' }
VkFormat class >> r64g64b64a64Sint [
	"VK_FORMAT_R64G64B64A64_SINT"

	^ 120
]

{ #category : 'generated' }
VkFormat class >> r64g64b64a64Uint [
	"VK_FORMAT_R64G64B64A64_UINT"

	^ 119
]

{ #category : 'generated' }
VkFormat class >> r8BoolARM [
	"VK_FORMAT_R8_BOOL_ARM"

	^ 1000460000
]

{ #category : 'generated' }
VkFormat class >> r8SfloatFpencodingFloat8e4m3ARM [
	"VK_FORMAT_R8_SFLOAT_FPENCODING_FLOAT8E4M3_ARM"

	^ 1000460002
]

{ #category : 'generated' }
VkFormat class >> r8SfloatFpencodingFloat8e5m2ARM [
	"VK_FORMAT_R8_SFLOAT_FPENCODING_FLOAT8E5M2_ARM"

	^ 1000460003
]

{ #category : 'generated' }
VkFormat class >> r8Sint [
	"VK_FORMAT_R8_SINT"

	^ 14
]

{ #category : 'generated' }
VkFormat class >> r8Snorm [
	"VK_FORMAT_R8_SNORM"

	^ 10
]

{ #category : 'generated' }
VkFormat class >> r8Srgb [
	"VK_FORMAT_R8_SRGB"

	^ 15
]

{ #category : 'generated' }
VkFormat class >> r8Sscaled [
	"VK_FORMAT_R8_SSCALED"

	^ 12
]

{ #category : 'generated' }
VkFormat class >> r8Uint [
	"VK_FORMAT_R8_UINT"

	^ 13
]

{ #category : 'generated' }
VkFormat class >> r8Unorm [
	"VK_FORMAT_R8_UNORM"

	^ 9
]

{ #category : 'generated' }
VkFormat class >> r8Uscaled [
	"VK_FORMAT_R8_USCALED"

	^ 11
]

{ #category : 'generated' }
VkFormat class >> r8g8Sint [
	"VK_FORMAT_R8G8_SINT"

	^ 21
]

{ #category : 'generated' }
VkFormat class >> r8g8Snorm [
	"VK_FORMAT_R8G8_SNORM"

	^ 17
]

{ #category : 'generated' }
VkFormat class >> r8g8Srgb [
	"VK_FORMAT_R8G8_SRGB"

	^ 22
]

{ #category : 'generated' }
VkFormat class >> r8g8Sscaled [
	"VK_FORMAT_R8G8_SSCALED"

	^ 19
]

{ #category : 'generated' }
VkFormat class >> r8g8Uint [
	"VK_FORMAT_R8G8_UINT"

	^ 20
]

{ #category : 'generated' }
VkFormat class >> r8g8Unorm [
	"VK_FORMAT_R8G8_UNORM"

	^ 16
]

{ #category : 'generated' }
VkFormat class >> r8g8Uscaled [
	"VK_FORMAT_R8G8_USCALED"

	^ 18
]

{ #category : 'generated' }
VkFormat class >> r8g8b8Sint [
	"VK_FORMAT_R8G8B8_SINT"

	^ 28
]

{ #category : 'generated' }
VkFormat class >> r8g8b8Snorm [
	"VK_FORMAT_R8G8B8_SNORM"

	^ 24
]

{ #category : 'generated' }
VkFormat class >> r8g8b8Srgb [
	"VK_FORMAT_R8G8B8_SRGB"

	^ 29
]

{ #category : 'generated' }
VkFormat class >> r8g8b8Sscaled [
	"VK_FORMAT_R8G8B8_SSCALED"

	^ 26
]

{ #category : 'generated' }
VkFormat class >> r8g8b8Uint [
	"VK_FORMAT_R8G8B8_UINT"

	^ 27
]

{ #category : 'generated' }
VkFormat class >> r8g8b8Unorm [
	"VK_FORMAT_R8G8B8_UNORM"

	^ 23
]

{ #category : 'generated' }
VkFormat class >> r8g8b8Uscaled [
	"VK_FORMAT_R8G8B8_USCALED"

	^ 25
]

{ #category : 'generated' }
VkFormat class >> r8g8b8a8Sint [
	"VK_FORMAT_R8G8B8A8_SINT"

	^ 42
]

{ #category : 'generated' }
VkFormat class >> r8g8b8a8Snorm [
	"VK_FORMAT_R8G8B8A8_SNORM"

	^ 38
]

{ #category : 'generated' }
VkFormat class >> r8g8b8a8Srgb [
	"VK_FORMAT_R8G8B8A8_SRGB"

	^ 43
]

{ #category : 'generated' }
VkFormat class >> r8g8b8a8Sscaled [
	"VK_FORMAT_R8G8B8A8_SSCALED"

	^ 40
]

{ #category : 'generated' }
VkFormat class >> r8g8b8a8Uint [
	"VK_FORMAT_R8G8B8A8_UINT"

	^ 41
]

{ #category : 'generated' }
VkFormat class >> r8g8b8a8Unorm [
	"VK_FORMAT_R8G8B8A8_UNORM"

	^ 37
]

{ #category : 'generated' }
VkFormat class >> r8g8b8a8Uscaled [
	"VK_FORMAT_R8G8B8A8_USCALED"

	^ 39
]

{ #category : 'generated' }
VkFormat class >> s8Uint [
	"VK_FORMAT_S8_UINT"

	^ 127
]

{ #category : 'generated' }
VkFormat class >> undefined [
	"VK_FORMAT_UNDEFINED"

	^ 0
]

{ #category : 'generated' }
VkFormat class >> x8D24UnormPack32 [
	"VK_FORMAT_X8_D24_UNORM_PACK32"

	^ 125
]
