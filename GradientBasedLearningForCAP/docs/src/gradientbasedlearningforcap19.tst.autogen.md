
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfLenses.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> A = ObjectConstructor( Lenses, [ Smooth[1], Smooth[2] ] )
(ℝ^1, ℝ^2)

julia> IsWellDefined( A )
true

julia> CapCategory( A )
CategoryOfLenses( SkeletalSmoothMaps )

julia> A_datum = ObjectDatum( A )
[ ℝ^1, ℝ^2 ]

julia> CapCategory( A_datum[1] )
SkeletalSmoothMaps

julia> B = ObjectConstructor( Lenses, [ Smooth[3], Smooth[4] ] )
(ℝ^3, ℝ^4)

julia> get = RandomMorphism( Smooth[1], Smooth[3], 5 )
ℝ^1 -> ℝ^3

julia> put = RandomMorphism( Smooth[1 + 4], Smooth[2], 5 )
ℝ^5 -> ℝ^2

julia> f = MorphismConstructor( Lenses, A, [ get, put ], B )
(ℝ^1, ℝ^2) -> (ℝ^3, ℝ^4) defined by:

Get Morphism:
------------
ℝ^1 -> ℝ^3

Put Morphism:
------------
ℝ^5 -> ℝ^2

julia> MorphismDatum( f )
[ ℝ^1 -> ℝ^3, ℝ^5 -> ℝ^2 ]

julia> IsWellDefined( f )
true

julia> Display( f )
(ℝ^1, ℝ^2) -> (ℝ^3, ℝ^4) defined by:

Get Morphism:
------------
ℝ^1 -> ℝ^3

‣ 0.766 * x1 ^ 4 + 0.234
‣ 1. * x1 ^ 4 + 0.388
‣ 0.459 * x1 ^ 4 + 0.278

Put Morphism:
------------
ℝ^5 -> ℝ^2

‣ 0.677 * x1 ^ 5 + 0.19 * x2 ^ 4 + 0.659 * x3 ^ 4
+ 0.859 * x4 ^ 5 + 0.28 * x5 ^ 1 + 0.216
‣ 0.37 * x1 ^ 5 + 0.571 * x2 ^ 4 + 0.835 * x3 ^ 4
+ 0.773 * x4 ^ 5 + 0.469 * x5 ^ 1 + 0.159

julia> id_A = IdentityMorphism( Lenses, A )
(ℝ^1, ℝ^2) -> (ℝ^1, ℝ^2) defined by:

Get Morphism:
------------
ℝ^1 -> ℝ^1

Put Morphism:
------------
ℝ^3 -> ℝ^2

julia> Display( id_A )
(ℝ^1, ℝ^2) -> (ℝ^1, ℝ^2) defined by:

Get Morphism:
------------
ℝ^1 -> ℝ^1

‣ x1

Put Morphism:
------------
ℝ^3 -> ℝ^2

‣ x2
‣ x3

julia> IsCongruentForMorphisms( PreCompose( id_A, f ), f )
true

julia> TensorUnit( Lenses )
(ℝ^0, ℝ^0)

julia> TensorProductOnObjects( A, B )
(ℝ^4, ℝ^6)

julia> f1 = RandomMorphism( A, B, 5 )
(ℝ^1, ℝ^2) -> (ℝ^3, ℝ^4) defined by:

Get Morphism:
------------
ℝ^1 -> ℝ^3

Put Morphism:
------------
ℝ^5 -> ℝ^2

julia> f2 = RandomMorphism( A, B, 5 )
(ℝ^1, ℝ^2) -> (ℝ^3, ℝ^4) defined by:

Get Morphism:
------------
ℝ^1 -> ℝ^3

Put Morphism:
------------
ℝ^5 -> ℝ^2

julia> f3 = RandomMorphism( A, B, 5 )
(ℝ^1, ℝ^2) -> (ℝ^3, ℝ^4) defined by:

Get Morphism:
------------
ℝ^1 -> ℝ^3

Put Morphism:
------------
ℝ^5 -> ℝ^2

julia> f1_f2 = TensorProductOnMorphisms( Lenses, f1, f2 )
(ℝ^2, ℝ^4) -> (ℝ^6, ℝ^8) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^6

Put Morphism:
------------
ℝ^10 -> ℝ^4

julia> f2_f3 = TensorProductOnMorphisms( Lenses, f2, f3 )
(ℝ^2, ℝ^4) -> (ℝ^6, ℝ^8) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^6

Put Morphism:
------------
ℝ^10 -> ℝ^4

julia> t1 = TensorProductOnMorphisms( Lenses, f1_f2, f3 )
(ℝ^3, ℝ^6) -> (ℝ^9, ℝ^12) defined by:

Get Morphism:
------------
ℝ^3 -> ℝ^9

Put Morphism:
------------
ℝ^15 -> ℝ^6

julia> t2 = TensorProductOnMorphisms( Lenses, f1, f2_f3 )
(ℝ^3, ℝ^6) -> (ℝ^9, ℝ^12) defined by:

Get Morphism:
------------
ℝ^3 -> ℝ^9

Put Morphism:
------------
ℝ^15 -> ℝ^6

julia> IsCongruentForMorphisms( t1, t2 )
true

julia> Display( Braiding( A, B ) )
(ℝ^4, ℝ^6) -> (ℝ^4, ℝ^6) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^4

‣ x2
‣ x3
‣ x4
‣ x1

Put Morphism:
------------
ℝ^10 -> ℝ^6

‣ x9
‣ x10
‣ x5
‣ x6
‣ x7
‣ x8

julia> Display( PreCompose( Braiding( A, B ), BraidingInverse( A, B ) ) )
(ℝ^4, ℝ^6) -> (ℝ^4, ℝ^6) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^4

‣ x1
‣ x2
‣ x3
‣ x4

Put Morphism:
------------
ℝ^10 -> ℝ^6

‣ x5
‣ x6
‣ x7
‣ x8
‣ x9
‣ x10

```
