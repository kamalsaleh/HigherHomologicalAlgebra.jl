
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/NeuralNetworks.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> affine_trans = Smooth.AffineTransformation( 2, 3 )
ℝ^11 -> ℝ^3

julia> Display( affine_trans )
ℝ^11 -> ℝ^3

‣ x1 * x10 + x2 * x11 + x3
‣ x4 * x10 + x5 * x11 + x6
‣ x7 * x10 + x8 * x11 + x9

julia> dummy_input = DummyInputForAffineTransformation( 2, 3, "w", "b", "z" )
[ w1_1, w2_1, b_1, w1_2, w2_2, b_2, w1_3, w2_3, b_3, z1, z2 ]

julia> Map( affine_trans )( dummy_input )
[ w1_1 * z1 + w2_1 * z2 + b_1,
  w1_2 * z1 + w2_2 * z2 + b_2,
  w1_3 * z1 + w2_3 * z2 + b_3 ]

julia> JacobianMatrix( affine_trans )( dummy_input )
[ [ z1, z2, 1, 0, 0, 0, 0, 0, 0, w1_1, w2_1 ],
  [ 0, 0, 0, z1, z2, 1, 0, 0, 0, w1_2, w2_2 ],
  [ 0, 0, 0, 0, 0, 0, z1, z2, 1, w1_3, w2_3 ] ]

```
