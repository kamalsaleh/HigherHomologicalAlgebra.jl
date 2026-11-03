
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfParametrisedMorphisms.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> iota = NaturalEmbedding( Smooth, Para )
Natural embedding into category of parametrised morphisms

julia> ApplyFunctor( iota, Smooth[1] )
ℝ^1

julia> psi = ApplyFunctor( iota, Smooth.Sum( 2 ) )
ℝ^2 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^0

Underlying Morphism:
-------------------
ℝ^2 -> ℝ^1

julia> Display( psi )
ℝ^2 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^0

Underlying Morphism:
-------------------
ℝ^2 -> ℝ^1

‣ x1 + x2

```
