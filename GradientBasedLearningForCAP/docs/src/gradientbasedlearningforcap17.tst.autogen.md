
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfLenses.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> R = ReverseDifferentialLensFunctor( Smooth, Lenses )
Embedding functor into category of lenses

julia> SourceOfFunctor( R )
SkeletalSmoothMaps

julia> RangeOfFunctor( R )
CategoryOfLenses( SkeletalSmoothMaps )

julia> f = DirectProductFunctorial( [ Smooth.Power(3), Smooth.Power(2) ] )
ℝ^2 -> ℝ^2

julia> Display( f )
ℝ^2 -> ℝ^2

‣ x1 ^ 3
‣ x2 ^ 2

julia> f = PreCompose( f, Smooth.Sum(2) )
ℝ^2 -> ℝ^1

julia> Display( f )
ℝ^2 -> ℝ^1

‣ x1 ^ 3 + x2 ^ 2

julia> Rf = ApplyFunctor( R, f );

julia> Display( Rf )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^1) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

‣ x1 ^ 3 + x2 ^ 2

Put Morphism:
------------
ℝ^3 -> ℝ^2

‣ x3 * (1 * (3 * x1 ^ 2) + 0)
‣ x3 * (0 + 1 * (2 * x2 ^ 1))

```
