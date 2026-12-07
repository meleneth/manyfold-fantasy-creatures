# Manyfold fantasy creatures

Modular fantasy creatures with individual component textures and skeletal
animation. The collection includes small mammals, beasts, insects, plants,
constructs, aquatic creatures, supernatural creatures, and a training dummy.
Creature models use shared anatomical and equipment meshes from
`manyfold-chibi-fantasy`.

Declare this repository in a consumer's Manyfoldfile.

```ruby
source :creatures, git: "https://github.com/meleneth/manyfold-fantasy-creatures.git", ref: "main"
select "model:creatures:wolf"
```

Run `manyfold install` to lock the repositories, then use `manyfold inspect
model:creatures:wolf` or `manyfold cook` with the native animation compiler.
Select `set:creatures:creatures` for the entire collection.

From this repository, run `manyfold install`, `manyfold check` and
`manyfold gallery --animation-compiler /path/to/manyfold_animation_compiler`
to preview models and clips. For the standalone consumer acceptance test, set
`MANYFOLD_CLI` and `MANYFOLD_ANIMATION_COMPILER` to those executable paths and
run `ruby tests/consumer_test.rb`. The test consumes the committed revision.
