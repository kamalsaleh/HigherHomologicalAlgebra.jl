
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfParametrisedMorphisms.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> Display( Para.Relu( 2 ) )
ℝ^2 -> ℝ^2 defined by:

Underlying Object:
-----------------
ℝ^0

Underlying Morphism:
-------------------
ℝ^2 -> ℝ^2

‣ Relu( x1 )
‣ Relu( x2 )

julia> dummy_input = DummyInputForAffineTransformation( 3, 2, "w", "b", "z" )
[ w1_1, w2_1, w3_1, b_1, w1_2, w2_2, w3_2, b_2, z1, z2, z3 ]

julia> affine_transformation = Para.AffineTransformation( 3, 2 );

julia> Display( affine_transformation; dummy_input = dummy_input )
ℝ^3 -> ℝ^2 defined by:

Underlying Object:
-----------------
ℝ^8

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^2

‣ w1_1 * z1 + w2_1 * z2 + w3_1 * z3 + b_1
‣ w1_2 * z1 + w2_2 * z2 + w3_2 * z3 + b_2

julia> "Let us convert these 2 togits to probabilities via softmax layer.";

julia> softmax_layer = Para.Softmax( 2 );

julia> Display( softmax_layer )
ℝ^2 -> ℝ^2 defined by:

Underlying Object:
-----------------
ℝ^0

Underlying Morphism:
-------------------
ℝ^2 -> ℝ^2

‣ Exp( x1 ) / (Exp( x1 ) + Exp( x2 ))
‣ Exp( x2 ) / (Exp( x1 ) + Exp( x2 ))

julia> probs = PreCompose( affine_transformation, softmax_layer );

julia> Display( probs; dummy_input = dummy_input )
ℝ^3 -> ℝ^2 defined by:

Underlying Object:
-----------------
ℝ^8

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^2

‣ Exp( w1_1 * z1 + w2_1 * z2 + w3_1 * z3 + b_1 )
   / (Exp( w1_1 * z1 + w2_1 * z2 + w3_1 * z3 + b_1 )
    + Exp( w1_2 * z1 + w2_2 * z2 + w3_2 * z3 + b_2 ))
‣ Exp( w1_2 * z1 + w2_2 * z2 + w3_2 * z3 + b_2 )
   / (Exp( w1_1 * z1 + w2_1 * z2 + w3_1 * z3 + b_1 )
    + Exp( w1_2 * z1 + w2_2 * z2 + w3_2 * z3 + b_2 ))

julia> parameters = [ 0.91, 0.24, 0.88, 0.59, 0.67, 0.05, 0.85, 0.31 ];

julia> logits = [ 1.0, 2.0, 3.0 ];

julia> Eval( probs, [ parameters, logits ] )
[ 0.729088, 0.270912 ]

```
