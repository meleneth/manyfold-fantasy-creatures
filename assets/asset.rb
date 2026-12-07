# frozen_string_literal: true

require_relative "animation/authoring"
extend FantasyCreaturesAuthoring

asset_tree :mesh, "meshes", extension: ".obj"
asset_tree :texture, "textures", extension: ".png"

rigs = File.join(__dir__, "animation/rigs.rb")
instance_eval(File.read(rigs), rigs)
models = File.join(__dir__, "models.rb")
creatures = instance_eval(File.read(models), models)
%w[woodland plains murky_swamp caves desert later_cycles clips].each do |catalog|
  path = File.join(__dir__, "animation/#{catalog}.rb")
  instance_eval(File.read(path), path)
end

asset_set :creatures, includes: creatures
