
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/NeuralNetworks.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> N213_Logits = NeuralNetworkLogitsMorphism( Para, 1, [ ], 1 )
ℝ^1 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^3 -> ℝ^1

julia> dummy_input = DummyInputForNeuralNetwork( 1, [ ], 1 )
[ w1_1_1, b1_1, z1 ]

julia> Display( N213_Logits; dummy_input = dummy_input )
ℝ^1 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^3 -> ℝ^1

‣ w1_1_1 * z1 + b1_1

julia> N213_Pred = PreCompose( N213_Logits, Para.Sigmoid( 1 ) )
ℝ^1 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^3 -> ℝ^1

julia> N213_Pred == NeuralNetworkPredictionMorphism( Para, 1, [ ], 1, "Sigmoid" )
true

julia> Display( N213_Pred; dummy_input = dummy_input )
ℝ^1 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^3 -> ℝ^1

‣ 1 / (1 + Exp( - (w1_1_1 * z1 + b1_1) ))

julia> N213_Loss = NeuralNetworkLossMorphism( Para, 1, [ ], 1, "Sigmoid" )
ℝ^2 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^4 -> ℝ^1

julia> vars = @Concatenation(
                        DummyInputStringsForNeuralNetwork( 1, [ ], 1 ),
                        [ "y1" ] )
[ "w1_1_1", "b1_1", "z1", "y1" ]

julia> dummy_input = CreateContextualVariables( vars )
[ w1_1_1, b1_1, z1, y1 ]

julia> Display( N213_Loss; dummy_input = dummy_input )
ℝ^2 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^4 -> ℝ^1

‣ Log( 1 + Exp( - (w1_1_1 * z1 + b1_1) ) ) + (1 - y1) * (w1_1_1 * z1 + b1_1)

```
