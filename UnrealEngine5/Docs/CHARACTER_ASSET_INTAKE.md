# Naija City — character asset intake

## Current visual references

The conversation contains reference images labelled **CGWINGS Realistic Modern Character Pack**. They show:
- Multiple male character appearances and outfits.
- Multiple female character appearances and outfits.
- Wireframe examples with displayed triangle counts including 16,649, 17,680, and 16,999.
- Close-up face references, including a female character with a short, voluminous brown hairstyle and a light-blue collared shirt.

These images are visual references only. They are not the original 3D model assets.

## Intended use

The character collection is the proposed starting reference library for:
- Main Story Mode characters: Karo, Zee, and Bami.
- Female NPCs.
- Male NPCs.
- Special/story characters.

Do not assign a specific pictured model to Karo, Zee, or Bami without the user's direction.

## Required source files

Locate the original model package and verify which of the following are included:
- Skeletal mesh files (prefer a supported interchange format such as FBX).
- Skeleton/rig and skin weights.
- Animation clips and any animation blueprint/demo project.
- Texture maps and material definitions.
- Hair meshes/cards and any transparency or strand textures.
- License/EULA and proof of permitted use in a commercial game.

## Unreal import and validation checklist

For each character:
1. Import the skeletal mesh and skeleton into UE5.
2. Check scale, orientation, bone hierarchy, skinning, and bind pose.
3. Preview idle, walk, run, turn, and other supplied animations.
4. Test facial materials, eye materials, hair, clothing, and texture assignments.
5. Check clipping and deformation at shoulders, elbows, hips, knees, and hands.
6. Create mobile-appropriate texture and material variants where required.
7. Measure triangle count, material slots, texture memory, and draw calls.
8. Test character switching and animation on target hardware.

## Dropbox search status

Earlier Dropbox searches did not locate confirmed Naija City character files or common model formats such as FBX, GLB, GLTF, OBJ, or Blender project files. The search was not a complete inspection of every file inside every archive, so the source package remains unverified.

Do not treat GTA V archives, vehicle files, or shaders as the source of this character pack. Do not import GTA V proprietary assets into Naija City.
