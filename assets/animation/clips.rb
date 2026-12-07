# frozen_string_literal: true

animation :quadruped_idle, rig: :wolf, role: :idle, duration: 2300, loop: true, transition: 120 do
  track :body do
    keyframe 900, scale: [1.028, 1.043, 1.019], translation: [0, 0.018, 0]
    keyframe 2300, scale: [1, 1, 1], translation: [0, 0, 0]
  end
  track :head do
    keyframe 600, rotation: [4, -8, 0]
    keyframe 1550, rotation: [0, 8, 2]
    keyframe 2300, rotation: [0, 0, 0]
  end
  track :tail do
    keyframe 560, rotation: [-8, -26, 0]
    keyframe 1700, rotation: [-8, 26, 0]
    keyframe 2300, rotation: [0, 0, 0]
  end
end

animation :quadruped_lunge, rig: :wolf, role: :attack, duration: 490, transition: 50 do
  track :body do
    keyframe 130, translation: [0, -0.08, -0.12], rotation: [12, 0, 0]
    keyframe 250, translation: [0, 0.12, 0.34], rotation: [-11, 0, 0]
    keyframe 360, translation: [0, 0, 0.20], rotation: [8, 0, 0]
    keyframe 490, translation: [0, 0, 0], rotation: [0, 0, 0]
  end
  track :neck do
    keyframe 130, rotation: [14, 0, 0]
    keyframe 240, rotation: [-24, 0, 0]
    keyframe 340, rotation: [11, 0, 0]
    keyframe 490, rotation: [0, 0, 0]
  end
  track :jaw do
    keyframe 190, rotation: [25, 0, 0]
    keyframe 285, rotation: [0, 0, 0]
  end
  %i[left_front_leg right_front_leg].each do |joint|
    track joint do
      keyframe 125, rotation: [-24, 0, 0]
      keyframe 250, rotation: [30, 0, 0]
      keyframe 490, rotation: [0, 0, 0]
    end
  end
end

animation :quadruped_howl, rig: :wolf, role: :cast, duration: 630, transition: 70 do
  track :neck do
    keyframe 270, rotation: [-33, 0, 0]
    keyframe 420, rotation: [-31, 0, 0]
    keyframe 630, rotation: [0, 0, 0]
  end
  track :jaw do
    keyframe 270, rotation: [22, 0, 0]
    keyframe 420, rotation: [19, 0, 0]
    keyframe 630, rotation: [0, 0, 0]
  end
end

animation :quadruped_hit, rig: :wolf, role: :hit, layer: :impact, additive: true,
          duration: 240, transition: 25, mask: { body: 0.6, neck: 1, tail: 0.8 } do
  track :body do
    keyframe 60, translation: [0, -0.035, -0.06]
    keyframe 240, translation: [0, 0, 0]
  end
  track :neck do
    keyframe 60, rotation: [-14, 17, 0]
    keyframe 240, rotation: [0, 0, 0]
  end
  track :tail do
    keyframe 60, rotation: [19, 0, 0]
    keyframe 240, rotation: [0, 0, 0]
  end
end

animation :quadruped_fall, rig: :wolf, role: :death, duration: 530, transition: 50 do
  track :body do
    keyframe 180, translation: [0, -0.18, 0.04], rotation: [13, 0, 17]
    keyframe 410, translation: [-0.06, -0.26, 0.04], rotation: [5, 0, 85]
    keyframe 530, translation: [-0.06, -0.26, 0.04], rotation: [5, 0, 89]
  end
  track :neck do
    keyframe 200, rotation: [18, 0, 0]
    keyframe 530, rotation: [8, 0, -8]
  end
  %i[left_front_leg right_front_leg left_rear_leg right_rear_leg].each do |joint|
    track joint do
      keyframe 160, rotation: [24, 0, 0]
      keyframe 530, rotation: [15, 0, 0]
    end
  end
end

phrase :quadruped, :alert, 2750, {
  660 => { neck: rotate(13, -18), head: rotate(14, -10), tail: rotate(-14, 20) },
  1040 => { neck: rotate(15, 15), head: rotate(18, 7), tail: rotate(0, -17) },
  1550 => { neck: rotate(-5, 19), head: rotate(-5, -9) },
  2750 => { neck: neutral, head: neutral, tail: neutral }
}, loop: true, transition: 120
phrase :quadruped, :claw, 500, {
  150 => { body: move(-0.085, -0.06, -0.08).merge(rotate(-8, 13, -12)), right_front_leg: rotate(-49, 0, 22) },
  245 => { body: move(0.065, 0.07, 0.27).merge(rotate(13, -15, 12)), right_front_leg: rotate(-67, -19, -16), neck: rotate(19) },
  365 => { body: move(0.03, -0.043, 0.09), right_front_paw: rotate(21), tail: rotate(0, 22) },
  500 => { body: neutral, right_front_leg: neutral, right_front_paw: neutral, neck: neutral, tail: neutral }
}, transition: 50
phrase :quadruped, :ranged, 520, {
  182 => { body: move(0, -0.07, -0.03), neck: rotate(-12), jaw: rotate(19) },
  253 => { body: move(0, -0.035, -0.13), neck: rotate(18), jaw: rotate(29) },
  342 => { neck: rotate(8), jaw: rotate(16) },
  520 => { body: neutral, neck: neutral, jaw: neutral }
}, transition: 46

phrase :quadruped, :evade, 395, {
  78 => { body: move(0.19, -0.065, -0.05).merge(rotate(0, 15, -10)), neck: rotate(0, -12), tail: rotate(0, -24) },
  176 => { body: move(0.10, 0.02, -0.085), tail: rotate(0, 20) },
  395 => { body: neutral, neck: neutral, tail: neutral }
}, additive: true, layer: :evasion, mask: { body: 1, neck: 0.7, tail: 0.8 }, transition: 27

%i[cat hare mouse squirrel meerkat bat moth dragonfly reptile].each do |family|
  distance = %i[bat moth dragonfly].include?(family) ? 0.30 : 0.20
  phrase family, :flee, 485, {
    117 => { body: move(0, -0.055, 0.04).merge(rotate(6, 25)) },
    242 => { body: move(distance, 0.08, -0.13).merge(rotate(-9, 89, 11)) },
    352 => { body: move(distance * 0.60, 0.015, -0.05).merge(rotate(0, 41)) },
    485 => { body: neutral }
  }, transition: 45
end


# A brief look around, pivoted from the sensory anatomy.
{
  mouse: :head, hare: :head, cat: :head, badger: :head, squirrel: :head,
  tree: :head, gel: :crown, toad: :head, spider: :body, quadruped: :head,
  boar: :neck, stag: :neck, bison: :neck, meerkat: :head, dragonfly: :head,
  mosquito: :head, snail: :head, bat: :head, moth: :head, drake: :head, raptor: :head,
  scorpion: :body, construct: :head, upright: :head, fungus: :cap, reptile: :head,
  wisp: :core, anomaly: :core, swimmer: :head, kraken: :mantle,
  beetle: :head, orchid: :bloom, dummy: :head
}.each do |family, joint|
  phrase family, :observe, 480, {
    120 => { joint => rotate(-7, -10) },
    286 => { joint => rotate(-4, 12) },
    480 => { joint => neutral }
  }, transition: 45
end
