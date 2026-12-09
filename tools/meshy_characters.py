"""The Meshy animal people (user request: the user's own models, made in
the dragon's and the new cat's style - tools/build_meshy_character.py
rigs them). Each one's measurements, in Meshy's frame (the model as
exported: its feet toward -z, facing -y, its left +x, about 1.9 tall),
read off its mesh - the trunk on the middle line (y, z), the limbs on its
left side (x, y, z; the right mirrored):

  height      the game's size of it (m, top to toe): its old namesake's
  joints      the skeleton's joints, standing in its A pose
  ears        [[point, ...]]: each ear (horn tuft...) from its root out,
              one bone between each two points - EarTailSway moves them
  tail        its root and what of the mesh is tail (behind y, below z,
              reached from the root over the mesh), how many bones, the
              way it's laid at rest (each bone's angle down from straight
              back, deg; None leaves it as made), how far its skin reaches
  paw         its paws (the old characters' kind, tools/build_meshy_character
              .paws, sized to its own arm - its bare wrist, or filling its
              sleeve's cuff): how many fingers (3), claws or not, the
              pads' and the claws' colours, how much wider than the dog's;
              where its sleeve ends (m along the forearm from the wrist
              joint - read off its arm's colours): within 3 cm of the
              wrist, the paw comes out of the cuff
  part_legs   its legs made as one, touching all the way down (the croc):
              each leg's inner side drawn in toward its own line, by this
              much, and the skin joining them taken off
  recolour    how its picture's repainted (build_meshy_character.RECOLOUR):
              black_bear, sika, black_face (its face's bounds, Meshy's
              frame: behind which y is the back of the head, in front of
              which the snout; the brow over the snout, the wool cap over
              the cheeks; the chin, the wool collar)
  mixamo      a Mixamo auto-rig of the same model (.fbx beside the Meshy
              export): its joints and skin in place of `joints` and bone
              heat
  mixamo_final a Mixamo auto-rig of the finished body (.fbx beside the
              Meshy export; the T pose tools/export_tpose.py writes out of
              the game's model): pass 2's joints and skin
  pass1_skin  pass 1's skin (its bone heat) kept for pass 2, as with `mixamo`
  slim        (across, front, back): the trunk drawn in by these fractions
              (needs `mixamo`)
  remove      [(centre, radius)]: bits of the generation to take off - a
              loose piece of the mesh lying wholly within `radius` of
              `centre`, pale (the croc's stray white ball on its back)

The sources (the user's ASSET1 release) stay out of the repo.
"""

CHARACTERS = {
    "bear2": dict(
        # (user's own remake: bear_Mixamo_v2.zip's bear_Mixamo_textured.fbx -
        # slimmer, its picture already black, standing in a T pose. Joints from
        # the user's Mixamo rig of it, bear_Mixamo_upload_1.fbx, taken 5.2 cm
        # back to the right: Mixamo had set the whole skeleton off the middle
        # line, the right hand's knuckles inside its palm. Bone heat skins it.
        # The hips out on the thighs' own middles: at Mixamo's, its splayed
        # legs stood straight came together, and crossed in the clips.)
        name="棕熊", meshy="bear_Mixamo", height=1.60,
        joints=dict(
            pelvis=(0.018, 0.553), spine_01=(0.022, 0.652), spine_02=(0.026, 0.768), spine_03=(0.032, 0.901),
            neck_01=(0.037, 1.050), Head=(0.013, 1.181), head_end=(-0.022, 1.367),
            clavicle=(0.081, 0.038, 1.029), upperarm=(0.215, 0.038, 0.988), lowerarm=(0.433, 0.046, 0.993),
            hand=(0.649, 0.012, 1.000), hand_end=(0.783, -0.034, 0.963),
            thigh=(0.130, 0.007, 0.498), calf=(0.187, 0.030, 0.257), foot=(0.222, 0.026, 0.112),
            ball=(0.204, -0.123, 0.018), toe=(0.188, -0.202, 0.014)),
        ears=[[(0.100, 0.0, 1.320), (0.110, -0.003, 1.360), (0.112, -0.005, 1.395)]],
        tail=dict(root=(0.0, 0.235, 0.550), behind=0.235, below=0.62, bones=2, angles=None, reach=0.05),
        # (pass 1's bone heat kept for pass 2: with the paws on, pass 2's
        # found no solution for most of the body)
        pass1_skin=True,
        paw=dict(sleeve=0.0, fingers=4, claw=True, pad=(0.10, 0.09, 0.09), claw_colour=(0.78, 0.74, 0.66)),
    ),
    "dog2": dict(
        name="柴犬", meshy="Cozy_Canine_Gentleman", height=1.69,
        joints=dict(
            pelvis=(-0.05, -0.02), spine_01=(-0.05, 0.12), spine_02=(-0.06, 0.27), spine_03=(-0.07, 0.40),
            neck_01=(-0.06, 0.56), Head=(-0.02, 0.66), head_end=(-0.04, 0.90),
            clavicle=(0.03, -0.04, 0.48), upperarm=(0.20, -0.02, 0.47), lowerarm=(0.37, 0.0, 0.27),
            hand=(0.54, 0.02, 0.06), hand_end=(0.62, 0.0, -0.15),
            thigh=(0.10, 0.0, -0.03), calf=(0.17, -0.07, -0.43), foot=(0.24, 0.02, -0.83),
            ball=(0.25, -0.18, -0.93), toe=(0.26, -0.29, -0.945)),
        ears=[[(0.09, 0.0, 0.92), (0.12, -0.08, 0.905), (0.16, -0.15, 0.88)]],
        tail=dict(root=(0.02, 0.05, 0.14), behind=0.08, below=0.2, bones=6, angles=(40, 25, 10, -5, -20, -30),
                  reach=0.09),
        paw=dict(sleeve=-0.05, claw=True, pad=(0.16, 0.12, 0.11)),
    ),
    "dog3": dict(
        name="牧羊犬", meshy="Sweater_Pup", height=1.69,
        joints=dict(
            pelvis=(-0.04, -0.02), spine_01=(-0.04, 0.12), spine_02=(-0.05, 0.27), spine_03=(-0.06, 0.40),
            neck_01=(-0.05, 0.55), Head=(-0.01, 0.63), head_end=(-0.02, 0.90),
            clavicle=(0.03, -0.05, 0.46), upperarm=(0.19, -0.05, 0.45), lowerarm=(0.34, -0.05, 0.27),
            hand=(0.48, -0.05, 0.06), hand_end=(0.62, -0.08, -0.13),
            thigh=(0.10, -0.04, -0.02), calf=(0.15, -0.08, -0.44), foot=(0.21, 0.0, -0.83),
            ball=(0.22, -0.18, -0.93), toe=(0.22, -0.29, -0.945)),
        ears=[[(0.08, -0.02, 0.93), (0.12, -0.07, 0.91), (0.16, -0.12, 0.88)]],
        tail=dict(root=(0.05, 0.07, 0.12), behind=0.09, below=0.2, bones=6, angles=(40, 25, 10, -5, -20, -30),
                  reach=0.10),
        paw=dict(sleeve=-0.045, claw=True, pad=(0.13, 0.11, 0.10)),
        mixamo_final="dog3_tpose_mixamo.fbx",
    ),
    "deer2": dict(
        name="紅鹿", meshy="Cozy_Woodland_Gentlem", height=1.97,
        joints=dict(
            pelvis=(0.07, -0.12), spine_01=(0.07, 0.0), spine_02=(0.07, 0.13), spine_03=(0.07, 0.27),
            neck_01=(0.07, 0.42), Head=(0.05, 0.58), head_end=(0.0, 0.80),
            clavicle=(0.03, 0.06, 0.33), upperarm=(0.17, 0.06, 0.32), lowerarm=(0.31, 0.06, 0.14),
            hand=(0.46, 0.05, -0.05), hand_end=(0.57, 0.03, -0.25),
            thigh=(0.09, 0.07, -0.15), calf=(0.14, -0.02, -0.50), foot=(0.19, 0.08, -0.84),
            ball=(0.20, -0.08, -0.93), toe=(0.20, -0.16, -0.945)),
        ears=[[(0.07, 0.02, 0.73), (0.15, 0.02, 0.745), (0.22, 0.01, 0.755)]],
        tail=None,
        recolour="sika",
        paw=dict(sleeve=-0.012, pad=(0.20, 0.14, 0.10)),
        mixamo_final="deer2_tpose_mixamo.fbx",
    ),
    "owl2": dict(
        name="角鴞", meshy="Professor_Hootsworth", height=1.62,
        joints=dict(
            pelvis=(-0.05, -0.08), spine_01=(-0.05, 0.05), spine_02=(-0.06, 0.20), spine_03=(-0.06, 0.35),
            neck_01=(-0.05, 0.52), Head=(-0.04, 0.62), head_end=(-0.04, 0.86),
            clavicle=(0.03, -0.05, 0.46), upperarm=(0.20, -0.05, 0.45), lowerarm=(0.38, -0.05, 0.25),
            hand=(0.565, -0.06, 0.05), hand_end=(0.78, -0.08, -0.17),
            thigh=(0.12, -0.05, -0.12), calf=(0.15, -0.03, -0.50), foot=(0.20, 0.0, -0.84),
            ball=(0.20, -0.20, -0.92), toe=(0.20, -0.38, -0.94)),
        ears=[[(0.09, -0.02, 0.84), (0.14, -0.05, 0.89), (0.18, -0.08, 0.945)]],
        tail=dict(root=(0.0, 0.06, 0.08), behind=0.07, below=0.12, bones=3, angles=None, reach=0.06),
        paw=dict(sleeve=-0.008, claw=True, pad=(0.62, 0.52, 0.30), claw_colour=(0.10, 0.09, 0.09)),
        mixamo_final="owl2_tpose_mixamo.fbx",
    ),
    "sheep2": dict(
        name="綿羊", meshy="Woolly_Wayfarer", height=1.62,
        joints=dict(
            pelvis=(0.06, -0.12), spine_01=(0.06, 0.0), spine_02=(0.06, 0.14), spine_03=(0.06, 0.29),
            neck_01=(0.05, 0.51), Head=(0.02, 0.66), head_end=(-0.02, 0.92),
            clavicle=(0.03, 0.06, 0.47), upperarm=(0.17, 0.06, 0.47), lowerarm=(0.33, 0.07, 0.26),
            hand=(0.50, 0.03, 0.02), hand_end=(0.60, 0.0, -0.17),
            thigh=(0.10, 0.06, -0.15), calf=(0.14, 0.02, -0.50), foot=(0.20, 0.08, -0.84),
            ball=(0.21, -0.08, -0.93), toe=(0.21, -0.16, -0.945)),
        ears=[[(0.10, 0.05, 0.78), (0.18, 0.05, 0.755), (0.27, 0.05, 0.72)]],
        tail=dict(root=(0.0, 0.19, 0.11), behind=0.21, below=0.2, bones=1, angles=None, reach=0.05),
        recolour="black_face",
        face=dict(back=0.04, snout=-0.15, brow=0.885, cap=0.845, chin=0.612, collar=0.64),
        paw=dict(sleeve=-0.01, pad=(0.07, 0.06, 0.06)),
        mixamo_final="sheep2_tpose_mixamo.fbx",
    ),
    "croc": dict(
        name="鱷魚", meshy="Cozy_Croc_Guy", height=1.65,
        joints=dict(
            pelvis=(-0.37, -0.10), spine_01=(-0.37, 0.05), spine_02=(-0.37, 0.20), spine_03=(-0.38, 0.35),
            neck_01=(-0.36, 0.54), Head=(-0.36, 0.64), head_end=(-0.40, 0.88),
            clavicle=(0.03, -0.40, 0.48), upperarm=(0.19, -0.42, 0.47), lowerarm=(0.36, -0.46, 0.30),
            hand=(0.54, -0.52, 0.10), hand_end=(0.68, -0.60, -0.13),
            thigh=(0.10, -0.42, -0.18), calf=(0.14, -0.45, -0.51), foot=(0.17, -0.38, -0.84),
            ball=(0.17, -0.50, -0.93), toe=(0.17, -0.62, -0.945)),
        ears=[],
        tail=dict(root=(0.0, -0.26, 0.0), behind=-0.22, below=0.06, bones=8,
                  angles=(20, 6, 0, -4, -7, -10, -13, -16), reach=0.10),
        remove=[((-0.012, -0.227, 0.08), 0.09)],
        paw=dict(sleeve=-0.022, claw=True, pad=(0.42, 0.44, 0.30), claw_colour=(0.80, 0.76, 0.64)),
        part_legs=0.72,
        mixamo_final="croc_tpose_mixamo.fbx",
    ),
    # User request (12/9): "青蛙取代商人、老龜取代柳" - the camp's merchant and the elder by the altar,
    # the user's Meshy models (Dapper Frog Gentleman, Peaceful Turtle Sage) on the game's skeleton, so they
    # move with every character's clips. The joints are those of the user's own Mixamo rigs of them
    # (Talking_1 the frog, Talking_2 the turtle - the turtle's first made whole by
    # tools/fix_turtle_shell.py, its shell on the spine alone), read off in Meshy's frame.
    "frog": dict(
        # (the merchant's old size: he stands inside his stall - CampStage.MERCHANT_SCALE on top)
        name="青蛙商人", meshy="Dapper_Frog_Gentleman", height=1.25,
        joints=dict(
            pelvis=(0.051, -0.127), spine_01=(0.042, 0.0), spine_02=(0.031, 0.149), spine_03=(0.018, 0.319),
            neck_01=(0.004, 0.511), Head=(-0.071, 0.722), head_end=(-0.129, 0.887),
            clavicle=(0.109, 0.005, 0.476), upperarm=(0.330, 0.007, 0.407), lowerarm=(0.472, -0.008, 0.304),
            hand=(0.702, -0.139, 0.200), hand_end=(0.943, -0.223, 0.005),
            thigh=(0.156, 0.034, -0.198), calf=(0.159, 0.031, -0.554), foot=(0.183, 0.122, -0.826),
            ball=(0.321, -0.122, -0.916), toe=(0.373, -0.219, -0.919)),
        ears=[],
        tail=None,
        paw=dict(fingers=4, pad=(0.70, 0.76, 0.42)),
        mixamo="frog_mixamo.fbx",
    ),
    "turtle": dict(
        # (an old one, a little shorter than the travellers)
        name="老龜", meshy="Peaceful_Turtle_Sage", height=1.50,
        joints=dict(
            pelvis=(-0.068, -0.273), spine_01=(-0.070, -0.127), spine_02=(-0.073, 0.043), spine_03=(-0.076, 0.238),
            neck_01=(-0.080, 0.457), Head=(-0.197, 0.726), head_end=(-0.292, 0.944),
            clavicle=(0.114, -0.080, 0.403), upperarm=(0.347, -0.080, 0.295), lowerarm=(0.447, -0.080, 0.254),
            hand=(0.623, -0.117, 0.229), hand_end=(0.825, -0.156, 0.124),
            thigh=(0.153, -0.075, -0.354), calf=(0.198, -0.123, -0.651), foot=(0.195, -0.073, -0.851),
            ball=(0.230, -0.150, -0.941), toe=(0.255, -0.206, -0.946)),
        ears=[],
        # (its short tail, under the shell's back rim)
        tail=dict(root=(0.0, 0.17, -0.50), behind=0.15, below=-0.47, bones=2, angles=None, reach=0.05),
        paw=dict(fingers=4, claw=True, pad=(0.40, 0.42, 0.34), claw_colour=(0.80, 0.76, 0.64)),
        mixamo="turtle_mixamo.fbx",
    ),
    # User request (12/9): the clever crow who gathers the humans' relics (docs/CROW_PROMPT.md) - the user's Meshy
    # "Clockwork Raven", its joints from the user's Mixamo rig (Talking_3). Mixamo gave its long tail fan to the two
    # legs, its middle pulled apart as they move: here it's a tail, on bones of its own (EarTailSway). ("raven":
    # the villages' little crow, run3d/crow.glb, has the name.)
    "raven": dict(
        # (a little shorter than the travellers - mine for now)
        name="烏鴉", meshy="The_Clockwork_Raven", height=1.55,
        joints=dict(
            pelvis=(-0.082, 0.054), spine_01=(-0.079, 0.164), spine_02=(-0.074, 0.293), spine_03=(-0.069, 0.440),
            neck_01=(-0.063, 0.605), Head=(-0.124, 0.759), head_end=(-0.193, 0.936),
            clavicle=(0.067, -0.063, 0.578), upperarm=(0.207, -0.063, 0.523), lowerarm=(0.402, -0.069, 0.301),
            hand=(0.579, -0.106, 0.131), hand_end=(0.730, -0.185, -0.086),
            thigh=(0.102, -0.107, -0.007), calf=(0.118, -0.099, -0.429), foot=(0.152, -0.103, -0.864),
            ball=(0.189, -0.236, -0.945), toe=(0.222, -0.333, -0.945)),
        ears=[],
        # (its tail fan, from under the jacket at the small of its back down behind its legs)
        tail=dict(root=(0.0, 0.12, -0.05), behind=0.10, below=0.0, bones=3, angles=None, reach=0.06),
        paw=dict(fingers=4, claw=True, pad=(0.12, 0.12, 0.13), claw_colour=(0.30, 0.30, 0.32)),
        mixamo="raven_mixamo.fbx",
    ),
}
