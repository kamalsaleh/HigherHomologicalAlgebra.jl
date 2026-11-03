
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfLenses.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> optimizer = Lenses.GradientDescentOptimizer( :learning_rate = 0.01 )( 2 )
(ℝ^2, ℝ^2) -> (ℝ^2, ℝ^2) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^2

Put Morphism:
------------
ℝ^4 -> ℝ^2

julia> dummy_input = [ "theta_1", "theta_2", "g1", "g2" ];

julia> dummy_input = CreateContextualVariables( dummy_input )
[ theta_1, theta_2, g1, g2 ]

julia> Display( optimizer; dummy_input = dummy_input )
(ℝ^2, ℝ^2) -> (ℝ^2, ℝ^2) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^2

‣ theta_1
‣ theta_2
Put Morphism:
------------
ℝ^4 -> ℝ^2

‣ theta_1 + 0.01 * g1
‣ theta_2 + 0.01 * g2

julia> optimizer = Lenses.GradientDescentWithMomentumOptimizer(
                    :learning_rate = 0.01, momentum = 0.9 )( 2 )
(ℝ^4, ℝ^4) -> (ℝ^2, ℝ^2) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^2

Put Morphism:
------------
ℝ^6 -> ℝ^4

julia> dummy_input = [ "s1", "s2", "theta_1", "theta_2", "g1", "g2" ];

julia> dummy_input = CreateContextualVariables( dummy_input )
[ s1, s2, theta_1, theta_2, g1, g2 ]

julia> Display( optimizer; dummy_input = dummy_input )
(ℝ^4, ℝ^4) -> (ℝ^2, ℝ^2) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^2

‣ theta_1
‣ theta_2
Put Morphism:
------------
ℝ^6 -> ℝ^4

‣ 0.9 * s1 + 0.01 * g1
‣ 0.9 * s2 + 0.01 * g2
‣ theta_1 + (0.9 * s1 + 0.01 * g1)
‣ theta_2 + (0.9 * s2 + 0.01 * g2)

julia> optimizer = Lenses.AdagradOptimizer( :learning_rate = 0.01 )( 2 )
(ℝ^4, ℝ^4) -> (ℝ^2, ℝ^2) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^2

Put Morphism:
------------
ℝ^6 -> ℝ^4

julia> Display( optimizer; dummy_input = dummy_input )
(ℝ^4, ℝ^4) -> (ℝ^2, ℝ^2) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^2

‣ theta_1
‣ theta_2
Put Morphism:
------------
ℝ^6 -> ℝ^4

‣ s1 + g1 ^ 2
‣ s2 + g2 ^ 2
‣ theta_1 + 0.01 * g1 / (1.e-07 + Sqrt( s1 + g1 ^ 2 ))
‣ theta_2 + 0.01 * g2 / (1.e-07 + Sqrt( s2 + g2 ^ 2 ))

julia> optimizer = Lenses.AdamOptimizer(
                  :learning_rate = 0.01, beta_1 = 0.9, beta_2 = 0.999 )( 2 )
(ℝ^7, ℝ^7) -> (ℝ^2, ℝ^2) defined by:

Get Morphism:
------------
ℝ^7 -> ℝ^2
Put Morphism:
------------
ℝ^9 -> ℝ^7

julia> dummy_input =
          [ "t", "m1", "m2", "v1", "v2", "theta_1", "theta_2", "g1", "g2" ];

julia> dummy_input = CreateContextualVariables( dummy_input )
[ t, m1, m2, v1, v2, theta_1, theta_2, g1, g2 ]

julia> Display( optimizer; dummy_input = dummy_input )
(ℝ^7, ℝ^7) -> (ℝ^2, ℝ^2) defined by:

Get Morphism:
------------
ℝ^7 -> ℝ^2

‣ theta_1
‣ theta_2
Put Morphism:
------------
ℝ^9 -> ℝ^7

‣ t + 1
‣ 0.9 * m1 + 0.1 * g1
‣ 0.9 * m2 + 0.1 * g2
‣ 0.999 * v1 + 0.001 * g1 ^ 2
‣ 0.999 * v2 + 0.001 * g2 ^ 2
‣ theta_1 + 0.01 /
 (1 - 0.999 ^ t) *
    ((0.9 * m1 + 0.1 * g1) /
        (1.e-07 + Sqrt( (0.999 * v1 + 0.001 * g1 ^ 2) / (1 - 0.999 ^ t) )))
‣ theta_2 + 0.01 /
 (1 - 0.999 ^ t) *
    ((0.9 * m2 + 0.1 * g2) /
        (1.e-07 + Sqrt( (0.999 * v2 + 0.001 * g2 ^ 2) / (1 - 0.999 ^ t) )))

```
