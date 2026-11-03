
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/ComputingTheNextLocalMimima/next_local_minima.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> f_smooth = PreCompose( Smooth,
                DirectProductFunctorial( Smooth, [ Smooth.Sin ^ 2, Smooth.Log ^ 2 ] ),
                Smooth.Sum( 2 ) )
ℝ^2 -> ℝ^1

julia> dummy_input = CreateContextualVariables( [ "theta_1", "theta_2" ] )
[ theta_1, theta_2 ]

julia> Display( f_smooth; dummy_input = dummy_input )
ℝ^2 -> ℝ^1

‣ Sin( theta_1 ) * Sin( theta_1 ) + Log( theta_2 ) * Log( theta_2 )

julia> f = MorphismConstructor( Para,
                ObjectConstructor( Para, Smooth[0] ),
                PairGAP( Smooth[2], f_smooth ),
                ObjectConstructor( Para, Smooth[1] ) )
ℝ^0 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^2 -> ℝ^1

julia> Display( f; dummy_input = dummy_input )
ℝ^0 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^2 -> ℝ^1

‣ Sin( theta_1 ) * Sin( theta_1 ) + Log( theta_2 ) * Log( theta_2 )

julia> optimizer = Lenses.AdamOptimizer( )
function( n ) ... end

julia> training_examples = [ [ ] ]
[ [ ] ]

julia> batch_size = 1
1

julia> one_epoch_update = OneEpochUpdateLens( f, optimizer, training_examples, batch_size )
(ℝ^7, ℝ^7) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^7 -> ℝ^1

Put Morphism:
------------
ℝ^7 -> ℝ^7

julia> dummy_input = CreateContextualVariables(
              [ "t", "m_1", "m_2", "v_1", "v_2", "theta_1", "theta_2" ] )
[ t, m_1, m_2, v_1, v_2, theta_1, theta_2 ]

julia> Display( one_epoch_update; dummy_input = dummy_input )
(ℝ^7, ℝ^7) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^7 -> ℝ^1

‣ (Sin( theta_1 ) * Sin( theta_1 ) + Log( theta_2 ) * Log( theta_2 )) / 1 / 1

Put Morphism:
------------
ℝ^7 -> ℝ^7

‣ t + 1
‣ 0.9 * m_1 + 0.1 * (-1 * ((1 * ((1 * (Sin( theta_1 ) * Cos( theta_1 ) + Sin( theta_1 ) * Cos( theta_1 )) + 0) * 1 + 0) * 1 + 0) * 1 + 0))
‣ 0.9 * m_2 + 0.1 * (-1 * (0 + (0 + 1 * (0 + (0 + 1 * (Log( theta_2 ) * (1 / theta_2) + Log( theta_2 ) * (1 / theta_2))) * 1) * 1) * 1))
‣ 0.999 * v_1 + 0.001 * (-1 * ((1 * ((1 * (Sin( theta_1 ) * Cos( theta_1 ) + Sin( theta_1 ) * Cos( theta_1 )) + 0) * 1 + 0) * 1 + 0) * 1 + 0)) ^ 2
‣ 0.999 * v_2 + 0.001 * (-1 * (0 + (0 + 1 * (0 + (0 + 1 * (Log( theta_2 ) * (1 / theta_2) + Log( theta_2 ) * (1 / theta_2))) * 1) * 1) * 1)) ^ 2
‣ theta_1 + 0.001 / (1 - 0.999 ^ t) * ((0.9 * m_1 + 0.1 * (-1 * ((1 * ((1 * (Sin( theta_1 ) * Cos( theta_1 ) + Sin( theta_1 ) * Cos( theta_1 )) + 0) * 1 + 0) * 1 + 0) * 1 + 0))) / (1.e-07 + Sqrt( (0.999 * v_1 + 0.001 * (-1 * ((1 * ((1 * (Sin( theta_1 ) * Cos( theta_1 ) + Sin( theta_1 ) * Cos( theta_1 )) + 0) * 1 + 0) * 1 + 0) * 1 + 0)) ^ 2) / (1 - 0.999 ^ t) )))
‣ theta_2 + 0.001 / (1 - 0.999 ^ t) * ((0.9 * m_2 + 0.1 * (-1 * (0 + (0 + 1 * (0 + (0 + 1 * (Log( theta_2 ) * (1 / theta_2) + Log( theta_2 ) * (1 / theta_2))) * 1) * 1) * 1))) / (1.e-07 + Sqrt( (0.999 * v_2 + 0.001 * (-1 * (0 + (0 + 1 * (0 + (0 + 1 * (Log( theta_2 ) * (1 / theta_2) + Log( theta_2 ) * (1 / theta_2))) * 1) * 1) * 1)) ^ 2) / (1 - 0.999 ^ t) )))

julia> w = [ 1, 0, 0, 0, 0, 1.58, 0.1 ]
[ 1, 0, 0, 0, 0, 1.58, 0.1 ]

julia> nr_epochs = 500
500

julia> w = Fit( one_epoch_update, nr_epochs, w; verbose = false )
[ 501, -9.35215e-12, 0.041779, 0.00821802, 1.5526, 3.14159, 0.980292 ]

julia> theta = w[ [ 6, 7 ] ]
[ 3.14159, 0.980292 ]

julia> Map( f_smooth )( theta )
[ 0.000396202 ]

```
