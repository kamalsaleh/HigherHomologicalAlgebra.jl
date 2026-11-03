
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfParametrisedMorphisms.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> Display( Para )
A CAP category with name CategoryOfParametrisedMorphisms( SkeletalSmoothMaps ):

12 primitive operations were used to derive 21 operations for this category

julia> R1 = Smooth[1]
ℝ^1

julia> R2 = Smooth[2]
ℝ^2

julia> R3 = Smooth[3]
ℝ^3

julia> R1 / Para
ℝ^1

julia> Para[1]
ℝ^1

julia> Para[1] == R1 / Para
true

julia> f = Para.Sin;

julia> Display( f )
ℝ^1 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^0

Underlying Morphism:
-------------------
ℝ^1 -> ℝ^1

‣ Sin( x1 )

julia> p1 = ProjectionInFactorOfDirectProduct( Smooth, [ R3, R3 ], 1 );

julia> Display( p1 )
ℝ^6 -> ℝ^3

‣ x1
‣ x2
‣ x3

julia> p2 = ProjectionInFactorOfDirectProduct( Smooth, [ R3, R3 ], 2 );

julia> Display( p2 )
ℝ^6 -> ℝ^3

‣ x4
‣ x5
‣ x6

julia> m = MultiplicationForMorphisms( p1, p2 )
ℝ^6 -> ℝ^3

julia> Display( m )
ℝ^6 -> ℝ^3

‣ x1 * x4
‣ x2 * x5
‣ x3 * x6

julia> h = MorphismConstructor( Para, Para[3], [ R3, m ], Para[3] );

julia> Display( h )
ℝ^3 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^3

Underlying Morphism:
-------------------
ℝ^6 -> ℝ^3

‣ x1 * x4
‣ x2 * x5
‣ x3 * x6

julia> dummy_input = CreateContextualVariables(
                          [ "w1", "w2", "w3", "z1", "z2", "z3" ] )
[ w1, w2, w3, z1, z2, z3 ]

julia> Display( h; dummy_input = dummy_input )
ℝ^3 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^3

Underlying Morphism:
-------------------
ℝ^6 -> ℝ^3

‣ w1 * z1
‣ w2 * z2
‣ w3 * z3

julia> r = DirectProductFunctorial( Smooth,
                [ Smooth.Sqrt, Smooth.Log, Smooth.Exp ] );

julia> Display( r )
ℝ^3 -> ℝ^3

‣ Sqrt( x1 )
‣ Log( x2 )
‣ Exp( x3 )

julia> g = ReparametriseMorphism( h, r );

julia> Display( g; dummy_input = dummy_input )
ℝ^3 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^3

Underlying Morphism:
-------------------
ℝ^6 -> ℝ^3

‣ Sqrt( w1 ) * z1
‣ Log( w2 ) * z2
‣ Exp( w3 ) * z3

```
