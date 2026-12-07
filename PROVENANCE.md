# Artwork provenance

The creature OBJ meshes, component PNGs, model recipes, rig definitions and
animation clips originated in meleneth/fairlanes under `assets/mobile` at
commit `d710da6b023261e848f93451ef59201cad6fa222`. OBJ and PNG files were
copied byte for byte. The Ruby recipes were adapted to Manyfold's package DSL.
Model dimensions, transforms, colors, joints, masks and keyframes retain their
authored values.

`ai-provenance.json` retains the original Git blob hashes, origin and review
status for the creature artwork recorded in Fairlanes. Its keys have been
updated to the package-relative paths. It includes historical texture records
whose source files had already been removed from Fairlanes. The current
artwork inventory is the OBJ and PNG tree declared by `assets/asset.rb`.

The package references shared anatomy and equipment meshes in
`meleneth/manyfold-chibi-fantasy`. The transitive repository retains those
assets and their provenance.
