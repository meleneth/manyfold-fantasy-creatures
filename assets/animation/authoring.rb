# frozen_string_literal: true

module FantasyCreaturesAuthoring
  # Creature kits are drawn in model space. Describe each joint's absolute
  # pivot and owned parts, then convert pivots to parent-local bind transforms.
  def articulated(family, models, joints)
    pivots = { root: [0, 0, 0] }
    skeleton(family) do
      bone :root
      joints.each do |name, parent, pivot, _|
        relative = pivot.zip(pivots.fetch(parent)).map { |a, b| a - b }
        bone name, parent: parent, translation: relative
        pivots[name] = pivot
      end
    end
    models.each do |model|
      configure_model(model) do
        skeleton family
        map_parts do |id, _|
          name = id.to_s.delete_prefix("skin_")
          owners = joints.select { |_, _, _, parts| parts === name }
          unless owners.size == 1
            raise Manyfold::Error, "model #{model}/#{id}: expected one articulated joint, found #{owners.size}"
          end
          { attach_to: owners.first.first }
        end
      end
    end
  end

  # Author sparse delta poses by joint. The clip DSL still validates and
  # serializes each channel independently.
  def motion(family, action, duration, tracks, **settings)
    animation(:"#{family}_#{action}", rig: (family == :quadruped ? :wolf : family), duration: duration, **settings) do
      tracks.each do |joint, frames|
        track joint do
          frames.each { |time, values| keyframe(time, **values) }
        end
      end
    end
  end

  def rotate(x, y = 0, z = 0) = { rotation: [x, y, z] }
  def move(x, y, z) = { translation: [x, y, z] }
  def stretch(x, y, z) = { scale: [x, y, z] }
  def neutral = Manyfold::Animation::IDENTITY

  # Pose sheets specify the movement signature. Each joint keeps its
  # authored windup, contact, and overshoot even when it moves on every phase.
  def phrase(family, action, duration, poses, **settings)
    tracks = {}
    poses.each do |time, pose|
      pose.each { |joint, values| (tracks[joint] ||= {})[time] = neutral.merge(values) }
    end
    motion(family, action, duration, tracks, **settings)
  end

  def creature_motion(family, pace:, idle:, alert:, windup:, contact:, settle:,
                      charge:, release:, recoil:, fallen:, ranged: false, support: false, guard: false)
    wind, impact, recover, finish = pace
    phrase family, :idle, 2400, { 750 => idle, 2400 => idle.transform_values { neutral } },
           loop: true, role: :idle, transition: 110
    phrase family, :alert, 2900, { 820 => idle, 1420 => alert, 2900 => alert.transform_values { neutral }
                                                    .merge(idle.transform_values { neutral }) },
           loop: true, transition: 110
    phrase family, :attack, finish, {
      wind => windup, impact => contact, recover => settle,
      finish => [windup, contact, settle].reduce(&:merge).transform_values { neutral }
    }, role: :attack, transition: 55
    phrase family, :cast, finish + 210, {
      wind + 85 => charge, impact + 110 => release, recover + 110 => settle,
      finish + 210 => charge.merge(release).merge(settle).transform_values { neutral }
    }, role: :cast, transition: 65
    phrase family, :hit, 255, { 60 => recoil, 255 => recoil.transform_values { neutral } },
           additive: true, role: :hit, layer: :impact, mask: recoil.transform_values { 1 }, transition: 25
    phrase family, :death, finish + 290, { wind => recoil, finish + 150 => fallen, finish + 290 => fallen },
           role: :death, transition: 55
    phrase family, :evade, 380, {
      70 => recoil.merge(root: move(0.15, -0.045, -0.05)),
      185 => { root: move(0.085, -0.018, 0.025) },
      380 => recoil.merge(root: neutral).transform_values { neutral }
    }, additive: true, layer: :evasion, mask: recoil.transform_values { 0.55 }.merge(root: 1), transition: 30
    if ranged
      phrase family, :ranged, finish, {
        wind => charge, impact => release.merge(root: move(0, 0.025, -0.10)),
        recover => { root: move(0, 0, -0.04) },
        finish => charge.merge(release).merge(root: neutral).transform_values { neutral }
      }, transition: 50
    end
    if support
      lifted = charge.merge(root: move(0, 0.075, 0))
      phrase family, :support, finish + 245, {
        wind + 115 => charge, impact + 185 => lifted, recover + 185 => lifted,
        finish + 245 => lifted.transform_values { neutral }
      }, transition: 65
    end
    if guard
      brace = windup.merge(root: move(0, -0.04, -0.06))
      phrase family, :guard, finish, {
        wind => brace, recover => brace, finish => brace.transform_values { neutral }
      }, transition: 50
    end
  end
end
