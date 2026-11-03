
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfSkeletalSmoothMaps.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Display( Smooth )
A CAP category with name SkeletalSmoothMaps:

49 primitive operations were used to derive 100 operations for this category which algorithmically
* IsLinearCategoryOverCommutativeSemiring
* IsCartesianCategory
* IsSymmetricMonoidalCategory
and furthermore mathematically
* IsStrictMonoidalCategory

julia> R2 = ObjectConstructor( Smooth, 2 )
ℝ^2

julia> R2 == Smooth.2
true

julia> r = RandomMorphism( R2, R2, 3 )
ℝ^2 -> ℝ^2

julia> Display( r )
ℝ^2 -> ℝ^2

‣ 0.766 * x1 ^ 1 + 0.234 * x2 ^ 2 + 1.
‣ 0.388 * x1 ^ 1 + 0.459 * x2 ^ 2 + 0.278

julia> f = MorphismConstructor( Smooth,
                Smooth.2,
                PairGAP(
                  x -> [ x[1] ^ 2 + Sin( x[2] ), Exp( x[1] ) + 3 * x[2] ],
                  x -> [ [ 2 * x[1], Cos( x[2] ) ], [ Exp( x[1] ), 3 ] ] ),
                Smooth.2 )
ℝ^2 -> ℝ^2

julia> Display( f )
ℝ^2 -> ℝ^2

‣ x1 ^ 2 + Sin( x2 )
‣ Exp( x1 ) + 3 * x2

julia> dummy_input = CreateContextualVariables( [ "x1", "x2" ] )
[ x1, x2 ]

julia> Map( f )( dummy_input )
[ x1 ^ 2 + Sin( x2 ), Exp( x1 ) + 3 * x2 ]

julia> JacobianMatrix( f )( dummy_input )
[ [ 2 * x1, Cos( x2 ) ], [ Exp( x1 ), 3 ] ]

julia> x = [ 0.2, 0.3 ]
[ 0.2, 0.3 ]

julia> Map( f )( x )
[ 0.33552, 2.1214 ]

julia> JacobianMatrix( f )( x )
[ [ 0.4, 0.955336 ], [ 1.2214, 3 ] ]

julia> g = MorphismConstructor( Smooth,
                Smooth.2,
                PairGAP(
                  x -> [ 3 * x[1], Exp( x[2] ), x[1] ^ 3 + Log( x[2] ) ],
                  x -> [ [ 3, 0 ],
                         [ 0, Exp( x[2] ) ],
                         [ 3 * x[1] ^ 2, 1 / x[2] ] ] ),
                Smooth.3 )
ℝ^2 -> ℝ^3

julia> Display( g )
ℝ^2 -> ℝ^3

‣ 3 * x1
‣ Exp( x2 )
‣ x1 ^ 3 + Log( x2 )

julia> Map( g )( dummy_input )
[ 3 * x1, Exp( x2 ), x1 ^ 3 + Log( x2 ) ]

julia> JacobianMatrix( g )( dummy_input )
[ [ 3, 0 ], [ 0, Exp( x2 ) ], [ 3 * x1 ^ 2, 1 / x2 ] ]

julia> h = PostCompose( g, f )
ℝ^2 -> ℝ^3

julia> Display( h )
ℝ^2 -> ℝ^3

‣ 3 * (x1 ^ 2 + Sin( x2 ))
‣ Exp( Exp( x1 ) + 3 * x2 )
‣ (x1 ^ 2 + Sin( x2 )) ^ 3 + Log( Exp( x1 ) + 3 * x2 )

julia> x
[ 0.2, 0.3 ]

julia> Map( h )( x )
[ 1.00656, 8.34283, 0.789848 ]

julia> Eval( h, x )
[ 1.00656, 8.34283, 0.789848 ]

julia> Map( g )( Map( f )( x ) )
[ 1.00656, 8.34283, 0.789848 ]

julia> JacobianMatrix( h )( x )
[ [ 1.2, 2.86601 ], [ 10.19, 25.0285 ], [ 0.710841, 1.7368 ] ]

julia> EvalJacobianMatrix( h, x )
[ [ 1.2, 2.86601 ], [ 10.19, 25.0285 ], [ 0.710841, 1.7368 ] ]

julia> JacobianMatrix( g )( Map( f )( x ) ) * JacobianMatrix( f )( x )
[ [ 1.2, 2.86601 ], [ 10.19, 25.0285 ], [ 0.710841, 1.7368 ] ]

julia> IsCongruentForMorphisms( Smooth, f + f, 2 * f )
true

julia> IsCongruentForMorphisms( Smooth, 2 * f - f, f )
true

julia> s = SimplifyMorphism( h, infinity )
ℝ^2 -> ℝ^3

julia> Display( s )
ℝ^2 -> ℝ^3

‣ 3 * x1 ^ 2 + 3 * Sin( x2 )
‣ Exp( 3 * x2 + Exp( x1 ) )
‣ (x1 ^ 2 + Sin( x2 )) ^ 3 + Log( 3 * x2 + Exp( x1 ) )

julia> R2 = Smooth[2]
ℝ^2

julia> R3 = Smooth[3]
ℝ^3

julia> DirectProduct( R2, R3 )
ℝ^5

julia> p1 = ProjectionInFactorOfDirectProduct( [ R2, R3 ], 1 )
ℝ^5 -> ℝ^2

julia> Display( p1 )
ℝ^5 -> ℝ^2

‣ x1
‣ x2

julia> p2 = ProjectionInFactorOfDirectProduct( [ R2, R3 ], 2 )
ℝ^5 -> ℝ^3

julia> Display( p2 )
ℝ^5 -> ℝ^3

‣ x3
‣ x4
‣ x5

julia> u = UniversalMorphismIntoDirectProduct( Smooth, [ f, g ] )
ℝ^2 -> ℝ^5

julia> Display( u )
ℝ^2 -> ℝ^5

‣ x1 ^ 2 + Sin( x2 )
‣ Exp( x1 ) + 3 * x2
‣ 3 * x1
‣ Exp( x2 )
‣ x1 ^ 3 + Log( x2 )

julia> PreCompose( Smooth, u, p1 ) == f
true

julia> PreCompose( Smooth, u, p2 ) == g
true

julia> Display( f )
ℝ^2 -> ℝ^2

‣ x1 ^ 2 + Sin( x2 )
‣ Exp( x1 ) + 3 * x2

julia> Display( g )
ℝ^2 -> ℝ^3
‣ 3 * x1
‣ Exp( x2 )
‣ x1 ^ 3 + Log( x2 )

julia> d = DirectProductFunctorial( Smooth, [ f, g ] )
ℝ^4 -> ℝ^5

julia> Display( d )
ℝ^4 -> ℝ^5

‣ x1 ^ 2 + Sin( x2 )
‣ Exp( x1 ) + 3 * x2
‣ 3 * x3
‣ Exp( x4 )
‣ x3 ^ 3 + Log( x4 )

julia> Rf = ReverseDifferential( f )
ℝ^4 -> ℝ^2

julia> Display( Rf )
ℝ^4 -> ℝ^2

‣ x3 * (2 * x1) + x4 * Exp( x1 )
‣ x3 * Cos( x2 ) + x4 * 3

julia> Display( Smooth.Sqrt )
ℝ^1 -> ℝ^1

‣ Sqrt( x1 )

julia> Display( Smooth.Exp )
ℝ^1 -> ℝ^1

‣ Exp( x1 )

julia> Display( Smooth.Log )
ℝ^1 -> ℝ^1

‣ Log( x1 )

julia> Display( Smooth.Sin )
ℝ^1 -> ℝ^1

‣ Sin( x1 )

julia> Display( Smooth.Cos )
ℝ^1 -> ℝ^1

‣ Cos( x1 )

julia> Display( Smooth.Constant( [ 1.2, 3.4 ] ) )
ℝ^0 -> ℝ^2

‣ 1.2
‣ 3.4

julia> Display( Smooth.Zero( 2, 3 ) )
ℝ^2 -> ℝ^3

‣ 0
‣ 0
‣ 0

julia> Display( Smooth.IdFunc( 2 ) )
ℝ^2 -> ℝ^2

‣ x1
‣ x2

julia> Display( Smooth.Relu( 2 ) )
ℝ^2 -> ℝ^2

‣ Relu( x1 )
‣ Relu( x2 )

julia> Display( Smooth.Mul( 3 ) )
ℝ^3 -> ℝ^1

‣ x1 * x2 * x3

julia> Display( Smooth.Sum( 3 ) )
ℝ^3 -> ℝ^1

‣ x1 + x2 + x3

julia> Display( Smooth.Mean( 3 ) )
ℝ^3 -> ℝ^1

‣ (x1 + x2 + x3) / 3

julia> Display( Smooth.Variance( 3 ) )
ℝ^3 -> ℝ^1

‣ ((x1 - (x1 + x2 + x3) / 3) ^ 2 + (x2 - (x1 + x2 + x3) / 3) ^ 2
   + (x3 - (x1 + x2 + x3) / 3) ^ 2) / 3

julia> Display( Smooth.StandardDeviation( 3 ) )
ℝ^3 -> ℝ^1

‣ Sqrt( ((x1 - (x1 + x2 + x3) / 3) ^ 2 + (x2 - (x1 + x2 + x3) / 3) ^ 2
  + (x3 - (x1 + x2 + x3) / 3) ^ 2) / 3 )

julia> Display( Smooth.Power( 6 ) )
ℝ^1 -> ℝ^1

‣ x1 ^ 6

julia> Display( Smooth.PowerBase( 6 ) )
ℝ^1 -> ℝ^1

‣ 6 ^ x1

julia> Display( Smooth.Sigmoid( 2 ) )
ℝ^2 -> ℝ^2

‣ 1 / (1 + Exp( - x1 ))
‣ 1 / (1 + Exp( - x2 ))

julia> Display( Smooth.Softmax( 2 ) )
ℝ^2 -> ℝ^2

‣ Exp( x1 ) / (Exp( x1 ) + Exp( x2 ))
‣ Exp( x2 ) / (Exp( x1 ) + Exp( x2 ))

julia> Display( Smooth.QuadraticLoss( 2 ) )
ℝ^4 -> ℝ^1

‣ ((x1 - x3) ^ 2 + (x2 - x4) ^ 2) / 2

julia> Display( Smooth.BinaryCrossEntropyLoss( 1 ) )
ℝ^2 -> ℝ^1

‣ - (x2 * Log( x1 ) + (1 - x2) * Log( 1 - x1 ))

julia> Display( Smooth.SigmoidBinaryCrossEntropyLoss( 1 ) )
ℝ^2 -> ℝ^1

‣ Log( 1 + Exp( - x1 ) ) + (1 - x2) * x1

julia> Display( Smooth.CrossEntropyLoss( 3 ) )
ℝ^6 -> ℝ^1

‣ (- (Log( x1 ) * x4 + Log( x2 ) * x5 + Log( x3 ) * x6)) / 3

julia> Display( Smooth.SoftmaxCrossEntropyLoss( 3 ) )
ℝ^6 -> ℝ^1

‣ ((Log( Exp( x1 ) + Exp( x2 ) + Exp( x3 ) ) - x1) * x4
  + (Log( Exp( x1 ) + Exp( x2 ) + Exp( x3 ) ) - x2) * x5
  + (Log( Exp( x1 ) + Exp( x2 ) + Exp( x3 ) ) - x3) * x6) / 3

```
