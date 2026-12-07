# frozen_string_literal: true

require "json"
require "minitest/autorun"
require "open3"
require "tmpdir"

class CreatureConsumerTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  CLI = File.expand_path(ENV.fetch("MANYFOLD_CLI"))
  COMPILER = File.expand_path(ENV.fetch("MANYFOLD_ANIMATION_COMPILER"))
  CHIBI = "https://github.com/meleneth/manyfold-chibi-fantasy.git"

  def test_consumer_cooks_the_creature_closure_with_or_without_a_direct_chibi_alias
    Dir.mktmpdir("creature-consumer") do |dir|
      manifest = File.join(dir, "Manyfoldfile")
      source = "source :creatures, git: #{ROOT.dump}, ref: 'main'\n"
      selection = "select 'set:creatures:creatures'\n"
      File.write(manifest, source + selection)
      command(RbConfig.ruby, CLI, "install", dir: dir)
      lock = File.read("#{manifest}.lock")
      resolved = JSON.parse(lock)
      assert_equal %w[chibi_fantasy fantasy_creatures], resolved.fetch("repositories").values.map { |entry| entry.fetch("package") }.sort
      assert_equal({ "chibi" => "chibi_fantasy" }, resolved.dig("graph", "fantasy_creatures"))

      cook(dir, "transitive")
      cooked = JSON.parse(File.read(File.join(dir, "transitive.json"))).fetch("assets")
      nodes = cooked.to_h { |asset| [asset.fetch("id"), asset] }
      assert_equal cooked.size, nodes.size
      models = cooked.select { |entry| entry.fetch("id").start_with?("model:fantasy_creatures/") }
      contract = JSON.parse(File.read(File.join(ROOT, "ManyfoldPackage.json")))
      expected = contract.fetch("exports").grep(/^model:/).map { |id| id.sub(":", ":fantasy_creatures/") }
      assert_equal expected.sort, models.map { |model| model.fetch("id") }.sort
      models.each do |entry|
        model = entry.fetch("model")
        rig = model.fetch("rig")
        assert_equal "ozz_rig_v1", nodes.fetch(rig).dig("artifact", "format")
        model.fetch("parts").each do |_, fields|
          assert_equal "mesh_f32le_p3_uv2_n3", nodes.fetch(fields.fetch("mesh")).dig("artifact", "format")
          assert_equal "rgba8", nodes.fetch(fields.fetch("texture")).dig("artifact", "format")
        end
      end
      assert nodes.key?("mesh:chibi_fantasy/torso")
      refute nodes.key?("model:chibi_fantasy/chibi")
      refute nodes.key?("mesh:chibi_fantasy/bow")
      refute nodes.key?("texture:chibi_fantasy/characters/parts/torso")
      assert nodes.key?("animation:fantasy_creatures/quadruped_claw")

      File.write(manifest, source + "source :chibi, git: #{CHIBI.dump}, ref: 'main'\n" + selection)
      command(RbConfig.ruby, CLI, "install", dir: dir)
      assert_equal lock, File.read("#{manifest}.lock")
      cook(dir, "direct")
      assert_equal File.binread(File.join(dir, "transitive.mfdb")), File.binread(File.join(dir, "direct.mfdb"))
      assert_equal File.read(File.join(dir, "transitive.json")), File.read(File.join(dir, "direct.json"))
    end
  end

  private

  def cook(dir, stem)
    command(RbConfig.ruby, CLI, "--reproducible", "cook", "#{stem}.json", "#{stem}.mfdb", COMPILER, dir: dir)
  end

  def command(*args, dir:)
    output, status = Open3.capture2e(*args, chdir: dir)
    assert status.success?, output
  end
end
