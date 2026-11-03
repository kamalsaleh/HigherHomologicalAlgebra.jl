
```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/NeuralNetwork_BinaryCrossEntropy/neural_network.g

julia> Smooth = SkeletalSmoothMaps
SkeletalSmoothMaps

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> hidden_layers = [ 6, 6, 6 ];

julia> f = NeuralNetworkLossMorphism( Para, 2, hidden_layers, 1, "Sigmoid" );

julia> optimizer = Lenses.GradientDescentOptimizer(; learning_rate = 0.01 )
function( n ) ... end

julia> training_examples_path = Filename(
          DirectoriesPackageLibrary("GradientBasedLearningForCAP", "examples")[1],
          "NeuralNetwork_BinaryCrossEntropy/data/training_examples.txt" );

julia> batch_size = 2
2

julia> one_epoch_update = OneEpochUpdateLens( f, optimizer,
                                training_examples_path, batch_size )
(ℝ^109, ℝ^109) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^109 -> ℝ^1

Put Morphism:
------------
ℝ^109 -> ℝ^109

julia> nr_weights = RankOfObject( Source( PutMorphism( one_epoch_update ) ) )
109

julia> rs = RandomSource( IsMersenneTwister, 1 );

julia> w = List( (1):(nr_weights), i -> 0.001 * Random( rs, (-1000):(1000) ) );

julia> w[(1):(5)]
[ 0.789, -0.767, -0.613, -0.542, 0.301 ]

julia> nr_epochs = 25
25

julia> w = Fit( one_epoch_update, nr_epochs, w; verbose = true );
Epoch  0/25 - loss == 0.6274786697292678
Epoch  1/25 - loss == 0.50764552556010512
Epoch  2/25 - loss == 0.46701509497218296
Epoch  3/25 - loss == 0.43998434603387304
Epoch  4/25 - loss == 0.41390897205434185
Epoch  5/25 - loss == 0.38668229524419645
Epoch  6/25 - loss == 0.3615103023137366
Epoch  7/25 - loss == 0.33852687543477167
Epoch  8/25 - loss == 0.31713408584173464
Epoch  9/25 - loss == 0.29842876608165969
Epoch 10/25 - loss == 0.28310739567373933
Epoch 11/25 - loss == 0.26735508537538627
Epoch 12/25 - loss == 0.25227135017462571
Epoch 13/25 - loss == 0.23858070423434527
Epoch 14/25 - loss == 0.22557724727481232
Epoch 15/25 - loss == 0.2151923109202202
Epoch 16/25 - loss == 0.20589044111812799
Epoch 17/25 - loss == 0.19857151366814263
Epoch 18/25 - loss == 0.19229381748983518
Epoch 19/25 - loss == 0.18814544378812006
Epoch 20/25 - loss == 0.18465371077598913
Epoch 21/25 - loss == 0.18166012790192537
Epoch 22/25 - loss == 0.17685616213693178
Epoch 23/25 - loss == 0.17665872918251943
Epoch 24/25 - loss == 0.17073585936950184
Epoch 25/25 - loss == 0.16744783175344116

julia> w
[ 1.47751, -0.285187, -1.87358, -1.87839, 0.687266,
  -0.88329, -0.607225, 0.57876, 0.084489, 1.1218,
  0.289778, -1.15844, 0.562299, -0.725222, 0.724775,
  0.643942, 0.202536, 0.131565, 0.768751, -0.345379,
  -0.147853, -1.52103, -1.26183, 1.39931, 0.00143737,
  -0.819752, -0.90015, -0.534457, 0.74204, -0.768,
  -1.85381, 0.225274, -0.384199, 1.1034, 0.82565,
  0.423966, 0.719847, 0.487972, 0.266537, -0.442324,
  0.520839, 0.306871, -0.205834, -0.314044, 0.0395323,
  -0.489954, -0.368816, 0.305383, -0.181872, 0.775344,
  -0.57507, -0.792, -0.937068, 1.39995, -0.0236236,
  0.370827, -0.778542, -0.783943, 0.034, 0.343554,
  -1.00419, 0.857391, -1.07632, -0.677147, 0.839605,
  0.719, 1.40418, -0.221851, 1.29824, 0.510027,
  0.217811, 0.344086, 0.579, 0.576412, 0.070248,
  -0.145523, 0.468713, 0.680618, 0.199966, -0.497,
  -0.408801, 0.0519444, -0.597412, 0.137205, 1.25696,
  -0.0884903, -0.252, -0.721624, -1.25962, 0.894349,
  0.447327, -1.00492, -1.54383, 0.464574, -0.723211,
  -0.108064, -0.486439, -0.385, -0.484, -0.862,
  -0.121845, 1.0856, 1.09068, 1.69466, 0.938733,
  0.529301, -0.465345, 1.23872, 1.07609 ]

julia> predict = NeuralNetworkPredictionMorphism( Para, 2, hidden_layers, 1, "Sigmoid" )
ℝ^2 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^109

Underlying Morphism:
-------------------
ℝ^111 -> ℝ^1

julia> predict_given_w = ReparametriseMorphism( predict, Smooth.Constant( w ) )
ℝ^2 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^0

Underlying Morphism:
-------------------
ℝ^2 -> ℝ^1

julia> predict_using_w = UnderlyingMorphism( predict_given_w )
ℝ^2 -> ℝ^1

julia> inputs = Cartesian( 0.1 * (-10):(10), 0.1 * (-10):(10) );

julia> predictions = List( inputs, x -> 
                  SelectBasedOnCondition( predict_using_w( x )[1] > 0.5, 1, 0 ) );

julia> # ScatterPlotUsingPython( inputs, predictions )

```

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/NeuralNetwork_CrossEntropy/neural_network.g

julia> Smooth = SkeletalSmoothMaps
SkeletalSmoothMaps

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> hidden_layers = [ 6, 6, 6 ];

julia> f = NeuralNetworkLossMorphism( Para, 2, hidden_layers, 3, "Softmax" );

julia> optimizer = Lenses.GradientDescentOptimizer(; learning_rate = 0.1 )
function( n ) ... end

julia> training_examples_path = Filename(
          DirectoriesPackageLibrary("GradientBasedLearningForCAP", "examples")[1],
          "NeuralNetwork_CrossEntropy/data/training_examples.txt" );

julia> batch_size = 4
4

julia> one_epoch_update = OneEpochUpdateLens( f, optimizer,
                                training_examples_path, batch_size )
(ℝ^123, ℝ^123) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^123 -> ℝ^1

Put Morphism:
------------
ℝ^123 -> ℝ^123

julia> nr_weights = RankOfObject( Source( PutMorphism( one_epoch_update ) ) )
123

julia> rs = RandomSource( IsMersenneTwister, 1 );

julia> w = List( (1):(nr_weights), i -> 0.001 * Random( rs, (-1000):(1000) ) );

julia> Display( w[(1):(5)] )
[ 0.789, -0.767, -0.613, -0.542, 0.301 ]

julia> nr_epochs = 16
16

julia> w = Fit( one_epoch_update, nr_epochs, w; verbose = true );
Epoch  0/16 - loss == 0.80405334335407785
Epoch  1/16 - loss == 0.18338542093217905
Epoch  2/16 - loss == 0.1491650040794873
Epoch  3/16 - loss == 0.13186409729963983
Epoch  4/16 - loss == 0.12293129048146505
Epoch  5/16 - loss == 0.11742704538825839
Epoch  6/16 - loss == 0.11191588532335346
Epoch  7/16 - loss == 0.10441947487056685
Epoch  8/16 - loss == 0.095102838431592687
Epoch  9/16 - loss == 0.092441708967385072
Epoch 10/16 - loss == 0.097057579505470393
Epoch 11/16 - loss == 0.093295953606638768
Epoch 12/16 - loss == 0.082114375099200984
Epoch 13/16 - loss == 0.082910416530212819
Epoch 14/16 - loss == 0.082815082271383303
Epoch 15/16 - loss == 0.085405485529683856
Epoch 16/16 - loss == 0.087825108242740729

julia> w
[ 0.789, -1.09294, -1.43008, -0.66714, 1.27126, -1.12774, -0.240397, 0.213, 
  -0.382376, 1.42204, 0.300837, -1.79451, 0.392967, -0.868913, 0.858, 
  1.16231, 0.769031, 0.309303, 0.555253, -0.142223, 0.0703106, -0.997, 
  -0.746, 0.9, -0.248, -0.801, -0.317, -0.826, 0.0491083, -1.51073, -1.01246, 
  0.371752, -0.852, 0.342548, 1.01666, 1.39005, 0.958034, 0.357176, 0.3225, 
  -0.29, -1.0095, 0.154876, -0.460859, -0.582425, 0.223943, -0.402, -0.368, 
  0.275911, -0.0791975, 0.0986371, -0.487903, -0.699542, -0.553485, 0.766, 
  1.88163, 0.903741, -0.895688, -0.949546, 0.034, 0.13, -0.91, 0.67043, 
  -0.784672, -0.195688, 1.49813, 0.881451, 0.679593, -0.380004, 0.743062, 
  0.529804, 0.221497, 0.487694, 1.12092, 1.38134, -0.313891, 0.780071, 
  0.00526383, 0.422997, 0.287254, -0.42555, -0.0525988, -0.159442, -0.256285, 
  -0.296361, 0.822117, -0.23663, -0.252, -0.986452, -0.955211, 0.52727, 
  0.261295, -0.867, -0.787, -0.395, -0.871, -0.205, -0.315, -0.385, 
  -0.292919, -1.46115, -0.634953, 0.818446, 0.903525, 0.833456, 1.59504, 
  -0.500531, -0.191608, 0.390861, 0.808496, -1.94883, 0.445591, -1.62511, 
  -0.601054, -0.154008, -1.20266, -0.255521, 0.989522, 0.29963, 0.372084, 
  1.07529, -0.909025, 0.454265, 0.539106 ]

julia> predict = NeuralNetworkPredictionMorphism( Para, 2, hidden_layers, 3, "Softmax" )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^123

Underlying Morphism:
-------------------
ℝ^125 -> ℝ^3

julia> predict_given_w = ReparametriseMorphism( predict, Smooth.Constant( w ) )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^0

Underlying Morphism:
-------------------
ℝ^2 -> ℝ^3

julia> predict_using_w = UnderlyingMorphism( predict_given_w )
ℝ^2 -> ℝ^3

julia> inputs = Cartesian( 0.1 * (-10):(10), 0.1 * (-10):(10) );

julia> predictions = List( inputs, x ->
            -1 + Position( predict_using_w( x ), Maximum( predict_using_w( x ) ) ) );

julia> # ScatterPlotUsingPython( inputs, predictions )

```

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/NeuralNetwork_QuadraticLoss/neural_network.g

julia> Smooth = SkeletalSmoothMaps
SkeletalSmoothMaps

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> f = NeuralNetworkLossMorphism( Para, 2, [ ], 1, "IdFunc" )
ℝ^3 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^3

Underlying Morphism:
-------------------
ℝ^6 -> ℝ^1

julia> optimizer = Lenses.AdamOptimizer()
function( n ) ... end

julia> training_examples_path = Filename(
            DirectoriesPackageLibrary("GradientBasedLearningForCAP", "examples")[1],
            "NeuralNetwork_QuadraticLoss/data/training_examples.txt" );

julia> batch_size = 5
5

julia> one_epoch_update = OneEpochUpdateLens( f, optimizer, 
                                training_examples_path, batch_size )
(ℝ^10, ℝ^10) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^10 -> ℝ^1

Put Morphism:
------------
ℝ^10 -> ℝ^10

julia> w = [ 1, 0, 0, 0, 0, 0, 0, 0.21, -0.31, 0.7 ]
[ 1, 0, 0, 0, 0, 0, 0, 0.21, -0.31, 0.7 ]

julia> nr_epochs = 30
30

julia> w = Fit( one_epoch_update, nr_epochs, w );
Epoch  0/30 - loss == 4.4574869198
Epoch  1/30 - loss == 1.0904439656285798
Epoch  2/30 - loss == 0.44893422753741707
Epoch  3/30 - loss == 0.24718222552679428
Epoch  4/30 - loss == 0.15816538314892969
Epoch  5/30 - loss == 0.11009214898573197
Epoch  6/30 - loss == 0.080765189573546586
Epoch  7/30 - loss == 0.061445427900729599
Epoch  8/30 - loss == 0.04803609207319106
Epoch  9/30 - loss == 0.038370239087861441
Epoch 10/30 - loss == 0.031199992288917108
Epoch 11/30 - loss == 0.025760084031019172
Epoch 12/30 - loss == 0.021557800050973547
Epoch 13/30 - loss == 0.018263315597330656
Epoch 14/30 - loss == 0.01564869258749324
Epoch 15/30 - loss == 0.013552162640841157
Epoch 16/30 - loss == 0.011856309185255345
Epoch 17/30 - loss == 0.010474254262187581
Epoch 18/30 - loss == 0.0093406409193010267
Epoch 19/30 - loss == 0.008405587711401704
Epoch 20/30 - loss == 0.0076305403249797375
Epoch 21/30 - loss == 0.0069853659369945552
Epoch 22/30 - loss == 0.0064462805409909937
Epoch 23/30 - loss == 0.0059943461353685126
Epoch 24/30 - loss == 0.0056143650058947617
Epoch 25/30 - loss == 0.0052940553411779294
Epoch 26/30 - loss == 0.0050234291867088457
Epoch 27/30 - loss == 0.0047943179297568897
Epoch 28/30 - loss == 0.0046000067074985669
Epoch 29/30 - loss == 0.004434950161766555
Epoch 30/30 - loss == 0.0042945495896027528

julia> w
[ 601, -0.00814765, -0.0328203, 0.00154532, 0.0208156, 0.0756998,
0.047054, 2.01399, -2.9546, 0.989903 ]

```

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/Expressions.g

julia> e1 = Expression( ["x", "y"], "x + Sin( y )" )
x + Sin( y )

julia> e2 = Expression( ["y", "z"], "( y + Sin( z ) ) ^ 2" )
(y + Sin( z )) ^ 2

julia> CategoriesOfObject( e1 )
[ "IsExtAElement", "IsNearAdditiveElement", "IsNearAdditiveElementWithZero",
  "IsNearAdditiveElementWithInverse", "IsAdditiveElement", "IsExtLElement",
  "IsExtRElement", "IsMultiplicativeElement", "IsExpression" ]

julia> KnownAttributesOfObject( e1 )
[ "StringGAP", "Variables" ]

julia> StringGAP( e1 )
"x + Sin( y )"

julia> Variables( e1 )
[ "x", "y" ]

julia> Variables( e2 )
[ "y", "z" ]

julia> e1 + e2
x + Sin( y ) + (y + Sin( z )) ^ 2

julia> e1 * e2
(x + Sin( y )) * (y + Sin( z )) ^ 2

julia> e = Sin( e1 ) / e2
Sin( x + Sin( y ) ) / (y + Sin( z )) ^ 2

julia> Variables( e )
[ "x", "y", "z" ]

julia> ConstantExpression( "tau" )
tau

julia> Variables( tau )
[  ]

julia> e3 = e1 * Sin( tau )
(x + Sin( y )) * Sin( tau )

julia> Variables( e3 )
[ "x", "y" ]

julia> f = AsFunction( e )
function( vec ) ... end

julia> Display( f )
function ( vec )
    local x, y, z
    @Assert( 0, IsDenseList( vec ) and Length( vec ) == 3 )
    x = vec[1]
    y = vec[2]
    z = vec[3]
    return Sin( x + Sin( y ) ) / (y + Sin( z )) ^ 2
end

julia> x = [ 3, 2, 4 ]
[ 3, 2, 4 ]

julia> f( x )
-0.449348

julia> dummy_input = CreateContextualVariables( [ "x1", "x2", "x3" ] )
[ x1, x2, x3 ]

julia> f( dummy_input )
Sin( x1 + Sin( x2 ) ) / (x2 + Sin( x3 )) ^ 2

julia> AssignExpressions( dummy_input )

julia> x1
x1

julia> Variables( x1 )
[ "x1", "x2", "x3" ]

julia> [ [ x1, x2 ] ] * [ [ x3 ], [ -x3 ] ]
[ [ x1 * x3 + x2 * (- x3) ] ]

```

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/generate_supported_cap_operations.g

julia> true
true

julia> CAP_INTERNAL_GENERATE_DOCUMENTATION_FOR_CATEGORY_INSTANCES(
            [
                [ SkeletalSmoothMaps, "SkeletalSmoothMaps", 0 ],
            ],
            "GradientBasedLearningForCAP",
            "SkeletalCategoryOfSmoothMaps.autogen.gd",
            "Skeletal Category of Smooth Maps",
            "Supported CAP Operations"
        )

```

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/CategoryOfSkeletalSmoothMaps.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> dummy_input = CreateContextualVariables( [ "x1", "x2" ] )
[ x1, x2 ]

julia> g1 = MorphismConstructor( Smooth,
                Smooth.2,
                PairGAP(
                  x -> [ 3 * x[1], Exp( x[2] ), x[1] ^ 3 + Log( x[2] ) ],
                  x -> [ [ 3, 0 ],
                         [ 0, Exp( x[2] ) ],
                         [ 3 * x[1] ^ 2, 1 / x[2] ] ] ),
                Smooth.3 )
ℝ^2 -> ℝ^3

julia> Display( g1 )
ℝ^2 -> ℝ^3
‣ 3 * x1
‣ Exp( x2 )
‣ x1 ^ 3 + Log( x2 )

julia> Map( g1 )( dummy_input )
[ 3 * x1, Exp( x2 ), x1 ^ 3 + Log( x2 ) ]

julia> JacobianMatrix( g1 )( dummy_input )
[ [ 3, 0 ], [ 0, Exp( x2 ) ], [ 3 * x1 ^ 2, 1 / x2 ] ]

julia> "# Use python to compute the Jacobian Matrix";

julia> g2 = SmoothMap( Smooth,
                Smooth.2,
                x -> [ 3 * x[1], Exp( x[2] ), x[1] ^ 3 + Log( x[2] ) ],
                Smooth.3,
                true
              )
ℝ^2 -> ℝ^3

julia> g1 == g2
true

julia> "# Use python to compute the Jacobian Matrix";

julia> g3 = SmoothMap( Smooth,
                Smooth.2,
                [ "3 * x1", "Exp( x2 )", "x1 ^ 3 + Log( x2 )" ],
                Smooth.3,
                true
              )
ℝ^2 -> ℝ^3

julia> g3 == g1
true

julia> "# Lazy evaluation of the Jacobian Matrix";

julia> g4 = SmoothMap( Smooth,
                Smooth.2,
                [ "3 * x1", "Exp( x2 )", "x1 ^ 3 + Log( x2 )" ],
                Smooth.3,
                false
              )
ℝ^2 -> ℝ^3

julia> g4 == g1
true

julia> Map( g4 )( dummy_input )
[ 3 * x1, Exp( x2 ), x1 ^ 3 + Log( x2 ) ]

julia> J = JacobianMatrix( g4 )( [ 1, 2 ] )
[ [ Diff( [ "x1", "x2" ], "3 * x1", 1 )( [ 1, 2 ] ),
      Diff( [ "x1", "x2" ], "3 * x1", 2 )( [ 1, 2 ] ) ], 
  [ Diff( [ "x1", "x2" ], "Exp( x2 )", 1 )( [ 1, 2 ] ),
      Diff( [ "x1", "x2" ], "Exp( x2 )", 2 )( [ 1, 2 ] ) ], 
  [ Diff( [ "x1", "x2" ], "x1 ^ 3 + Log( x2 )", 1 )( [ 1, 2 ] ), 
      Diff( [ "x1", "x2" ], "x1 ^ 3 + Log( x2 )", 2 )( [ 1, 2 ] ) ] ]

julia> "# Evaluation uses python to compute the derivatives";

julia> Eval( J[3][2] )
1/2

julia> Diff( [ "x1", "x2" ], "x1 ^ 3 + Log( x2 )", 2 )( [ 1, 2 ] )
1/2

julia> Eval( J )
[ [ 3, 0 ], [ 0, 7.38906 ], [ 3, 1/2 ] ]

```

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/generate_supported_cap_operations.g

julia> true
true

julia> Para = CategoryOfParametrisedMorphisms( SkeletalSmoothMaps );

julia> CAP_INTERNAL_GENERATE_DOCUMENTATION_FOR_CATEGORY_INSTANCES(
            [
                [ Para, "Category of Parametrised Smooth Maps", 0 ],
            ],
            "GradientBasedLearningForCAP",
            "CategoryOfParametrisedMorphisms.autogen.gd",
            "Category of Parametrised Morphisms",
            "Supported CAP Operations"
        )

julia> Lenses = CategoryOfLenses( SkeletalSmoothMaps );

julia> CAP_INTERNAL_GENERATE_DOCUMENTATION_FOR_CATEGORY_INSTANCES(
            [
                [ Lenses, "Category of Lenses of Smooth Maps", 0 ],
            ],
            "GradientBasedLearningForCAP",
            "CategoryOfLenses.autogen.gd",
            "Category of Lenses",
            "Supported CAP Operations"
        )

```

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/NeuralNetworks.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> N213_Logits = NeuralNetworkLogitsMorphism( Para, 2, [ 1 ], 3 )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^3

julia> dummy_input = DummyInputForNeuralNetwork( 2, [ 1 ], 3 )
[ w2_1_1, b2_1, w2_1_2, b2_2, w2_1_3, b2_3, w1_1_1, w1_2_1, b1_1, z1, z2 ]

julia> Display( N213_Logits; dummy_input = dummy_input )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^3

‣ w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1
‣ w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2
‣ w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3

julia> N213_Pred = NeuralNetworkPredictionMorphism( Para, 2, [ 1 ], 3, "IdFunc" )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^3

julia> N213_Pred == N213_Logits
true

julia> N213_Loss = NeuralNetworkLossMorphism( Para, 2, [ 1 ], 3, "IdFunc" )
ℝ^5 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^14 -> ℝ^1

julia> vars = @Concatenation(
                        DummyInputStringsForNeuralNetwork( 2, [ 1 ], 3 ),
                        DummyInputStrings( "y", 3 ) )
[ "w2_1_1", "b2_1", "w2_1_2", "b2_2", "w2_1_3", "b2_3", "w1_1_1", "w1_2_1", 
  "b1_1", "z1", "z2", "y1", "y2", "y3" ]

julia> dummy_input = CreateContextualVariables( vars )
[ w2_1_1, b2_1, w2_1_2, b2_2, w2_1_3, b2_3, w1_1_1, w1_2_1, b1_1, z1, z2,
  y1, y2, y3 ]

julia> Display( N213_Loss; dummy_input = dummy_input )
ℝ^5 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^14 -> ℝ^1

‣ ((w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1 - y1) ^ 2
   + (w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2 - y2) ^ 2
   + (w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3 - y3) ^ 2) / 3

```

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/NeuralNetworks.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> N213_Logits = NeuralNetworkLogitsMorphism( Para, 2, [ 1 ], 3 )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^3

julia> dummy_input = DummyInputForNeuralNetwork( 2, [ 1 ], 3 )
[ w2_1_1, b2_1, w2_1_2, b2_2, w2_1_3, b2_3, w1_1_1, w1_2_1, b1_1, z1, z2 ]

julia> Display( N213_Logits; dummy_input = dummy_input )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^3

‣ w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1
‣ w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2
‣ w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3

julia> N213_Pred = PreCompose( N213_Logits, Para.Softmax( 3 ) )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^3

julia> N213_Pred == NeuralNetworkPredictionMorphism( Para, 2, [ 1 ], 3, "Softmax" )
true

julia> Display( N213_Pred; dummy_input = dummy_input )
ℝ^2 -> ℝ^3 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^11 -> ℝ^3
‣ Exp( w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1 )
  / (Exp( w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1 )
     + Exp( w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2 )
       + Exp( w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3 ))
‣ Exp( w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2 )
  / (Exp( w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1 )
     + Exp( w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2 )
       + Exp( w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3 ))
‣ Exp( w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3 )
  / (Exp( w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1 )
     + Exp( w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2 )
       + Exp( w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3 ))

julia> N213_Loss = NeuralNetworkLossMorphism( Para, 2, [ 1 ], 3, "Softmax" )
ℝ^5 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^14 -> ℝ^1

julia> vars = @Concatenation(
                        DummyInputStringsForNeuralNetwork( 2, [ 1 ], 3 ),
                        DummyInputStrings( "y", 3 ) )
[ "w2_1_1", "b2_1", "w2_1_2", "b2_2", "w2_1_3", "b2_3", "w1_1_1", "w1_2_1", 
  "b1_1", "z1", "z2", "y1", "y2", "y3" ]

julia> dummy_input = CreateContextualVariables( vars )
[ w2_1_1, b2_1, w2_1_2, b2_2, w2_1_3, b2_3, w1_1_1, w1_2_1, b1_1, z1, z2,
  y1, y2, y3 ]

julia> Display( N213_Loss; dummy_input = dummy_input )
ℝ^5 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^9

Underlying Morphism:
-------------------
ℝ^14 -> ℝ^1

‣ (
    (
      Log(
        Exp( w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1 ) +
        Exp( w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2 ) +
        Exp( w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3 )
      )
      - (w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1)
    ) * y1 +
    (
      Log( Exp( w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1 ) +
           Exp( w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2 ) +
           Exp( w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3 )
      )
      - (w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2)
    ) * y2
    +
    (
      Log( Exp( w2_1_1 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_1 ) +
           Exp( w2_1_2 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_2 ) +
           Exp( w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3 )
      )
      - (w2_1_3 * Relu( w1_1_1 * z1 + w1_2_1 * z2 + b1_1 ) + b2_3)
    ) * y3
  ) / 3

```

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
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

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/OneEpochUpdateLens.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> D = [ Smooth.1, Smooth.1, Smooth.1, Smooth.1 ]
[ ℝ^1, ℝ^1, ℝ^1, ℝ^1 ]

julia> p1 = ProjectionInFactorOfDirectProduct( Smooth, D, 1 )
ℝ^4 -> ℝ^1

julia> p2 = ProjectionInFactorOfDirectProduct( Smooth, D, 2 )
ℝ^4 -> ℝ^1

julia> p3 = ProjectionInFactorOfDirectProduct( Smooth, D, 3 )
ℝ^4 -> ℝ^1

julia> p4 = ProjectionInFactorOfDirectProduct( Smooth, D, 4 )
ℝ^4 -> ℝ^1

julia> f = PreCompose( (p3 - p1), Smooth.Power(2) )
                + PreCompose( (p4 - p2), Smooth.Power(2) )
ℝ^4 -> ℝ^1

julia> dummy_input = CreateContextualVariables( [ "theta_1", "theta_2", "x1", "x2" ] )
[ theta_1, theta_2, x1, x2 ]

julia> Display( f; dummy_input = dummy_input )
ℝ^4 -> ℝ^1

‣ (x1 + (- theta_1)) ^ 2 + (x2 + (- theta_2)) ^ 2

julia> f = MorphismConstructor( Para, Para.2, [ Smooth.2, f ], Para.1 )
ℝ^2 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^4 -> ℝ^1

julia> Display( f; dummy_input = dummy_input )
ℝ^2 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^2

Underlying Morphism:
-------------------
ℝ^4 -> ℝ^1

‣ (x1 + (- theta_1)) ^ 2 + (x2 + (- theta_2)) ^ 2

julia> optimizer = Lenses.GradientDescentOptimizer( :learning_rate = 0.01 )
function( n ) ... end

julia> dummy_input = CreateContextualVariables( [ "theta_1", "theta_2", "g1", "g2" ] )
[ theta_1, theta_2, g1, g2 ]

julia> Display( optimizer( 2 ); dummy_input = dummy_input )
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

julia> update_lens_1 = OneEpochUpdateLens( f, optimizer, [ [ 1, 2 ] ], 1 )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

Put Morphism:
------------
ℝ^2 -> ℝ^2

julia> dummy_input = CreateContextualVariables( [ "theta_1", "theta_2" ] )
[ theta_1, theta_2 ]

julia> Display( update_lens_1; dummy_input = dummy_input )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

‣ ((1 + (- theta_1)) ^ 2 + (2 + (- theta_2)) ^ 2) / 1 / 1

Put Morphism:
------------
ℝ^2 -> ℝ^2

‣ theta_1 + 0.01 * (-1 * (0 + 0 + (1 * ((2 * (1 + (- theta_1)) ^ 1 * -1 + 0) * 1 
  + 0 + 0 + 0) * 1 + 0 + 0 + 0) * 1 + 0))
‣ theta_2 + 0.01 * (-1 * (0 + 0 + 0 + (0 + 1 * (0 +
  (0 + 2 * (2 + (- theta_2)) ^ 1 * -1) * 1 + 0 + 0) * 1 + 0 + 0) * 1))

julia> update_lens_1 = SimplifyMorphism( update_lens_1, infinity )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

Put Morphism:
------------
ℝ^2 -> ℝ^2

julia> Display( update_lens_1; dummy_input = dummy_input )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

‣ (theta_1 - 1) ^ 2 + (theta_2 - 2) ^ 2

Put Morphism:
------------
ℝ^2 -> ℝ^2

‣ 0.98 * theta_1 + 0.02
‣ 0.98 * theta_2 + 0.04

julia> update_lens_2 = OneEpochUpdateLens( f, optimizer, [ [ 3, 4 ] ], 1 )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

Put Morphism:
------------
ℝ^2 -> ℝ^2

julia> Display( update_lens_2; dummy_input = dummy_input )

(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

‣ ((3 + (- theta_1)) ^ 2 + (4 + (- theta_2)) ^ 2) / 1 / 1

Put Morphism:
------------
ℝ^2 -> ℝ^2

‣ theta_1 + 0.01 * (-1 * (0 + 0 + (1 * ((2 * (3 + (- theta_1)) ^ 1 * -1 + 0) * 1 
+ 0 + 0 + 0) * 1 + 0 + 0 + 0) * 1 + 0))
‣ theta_2 + 0.01 * (-1 * (0 + 0 + 0 + (0 + 1 * (0 +
(0 + 2 * (4 + (- theta_2)) ^ 1 * -1) * 1 + 0 + 0) * 1 + 0 + 0) * 1))

julia> update_lens_2 = SimplifyMorphism( update_lens_2, infinity )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

Put Morphism:
------------
ℝ^2 -> ℝ^2

julia> Display( update_lens_2; dummy_input = dummy_input )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

‣ (theta_1 - 3) ^ 2 + (theta_2 - 4) ^ 2

Put Morphism:
------------
ℝ^2 -> ℝ^2

‣ 0.98 * theta_1 + 0.06
‣ 0.98 * theta_2 + 0.08

julia> update_lens = OneEpochUpdateLens( f, optimizer, [ [ 1, 2 ], [ 3, 4 ] ], 1 )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

Put Morphism:
------------
ℝ^2 -> ℝ^2

julia> Display( update_lens; dummy_input = dummy_input )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

‣ (
    ((1 + (- theta_1)) ^ 2 + (2 + (- theta_2)) ^ 2) / 1 +
    ((3 + (- theta_1)) ^ 2 + (4 + (- theta_2)) ^ 2) / 1
  ) / 2

Put Morphism:
------------
ℝ^2 -> ℝ^2

‣ theta_1 + 0.01 * (-1 * (0 + 0 + (1 * ((2 * (1 + (- theta_1)) ^ 1 * -1 + 0) * 1
  + 0 + 0 + 0) * 1 + 0 + 0 + 0) * 1 + 0)) + 0.01 * (-1 * (0 + 0 +
  (1 * ((2 * (3 + (- (theta_1 + 0.01 * (-1 * (0 + 0 +
  (1 * ((2 * (1 + (- theta_1)) ^ 1 * -1 + 0) * 1 + 0 + 0 + 0) * 1
  + 0 + 0 + 0) * 1 + 0))))) ^ 1 * -1 + 0) * 1 + 0 + 0 + 0) * 1 + 0 + 0 + 0) * 1 
  + 0))
‣ theta_2 + 0.01 * (-1 * (0 + 0 + 0 + (0 + 1 * (0 + (0 + 2 * (2 + 
  (- theta_2)) ^ 1 * -1) * 1 + 0 + 0) * 1 + 0 + 0) * 1)) + 0.01
  * (-1 * (0 + 0 + 0 + (0 + 1 * (0 + (0 + 2 * (4 +
  (- (theta_2 + 0.01 * (-1 * (0 + 0 + 0 + (0 + 1 * (0 + (0 + 2 * (2 +
  (- theta_2)) ^ 1 * -1) * 1 + 0 + 0) * 1 + 0 + 0) * 1))))) ^ 1 * -1) * 1 
  + 0 + 0) * 1 + 0 + 0) * 1))

julia> update_lens = SimplifyMorphism( update_lens, infinity )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

Put Morphism:
------------
ℝ^2 -> ℝ^2

julia> Display( update_lens; dummy_input = dummy_input )
(ℝ^2, ℝ^2) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^2 -> ℝ^1

‣ theta_1 ^ 2 - 4 * theta_1 + theta_2 ^ 2 - 6 * theta_2 + 15

Put Morphism:
------------
ℝ^2 -> ℝ^2

‣ 0.9604 * theta_1 + 0.0796
‣ 0.9604 * theta_2 + 0.1192

julia> "If we used only update_lens_1, the parameters converge to (1,2)";

julia> theta = [ 0, 0 ];

julia> for i in (1):(1000) do theta = PutMorphism( update_lens_1 )( theta ); end

julia> theta
[ 1., 2. ]

julia> "If we used only update_lens_2, the parameters converge to (3,4)";

julia> theta = [ 0, 0 ];

julia> for i in (1):(1000) do theta = PutMorphism( update_lens_2 )( theta ); end

julia> theta
[ 3., 4. ]

julia> "If we use the combined update_lens, the parameters converge to (2,3)";

julia> theta = [ 0, 0 ];

julia> for i in (1):(1000) do theta = PutMorphism( update_lens )( theta ); end

julia> theta
[ 2.0101, 3.0101 ]

julia> "Inseated of manually applying the put-morphism, we can use the Fit operation:";

julia> "For example, to fit theta == (0,0) using 10 epochs:";

julia> theta = [ 0, 0 ];

julia> theta = Fit( update_lens, 10, theta )
Epoch  0/10 - loss == 15
Epoch  1/10 - loss == 13.9869448
Epoch  2/10 - loss == 13.052687681213568
Epoch  3/10 - loss == 12.19110535502379
Epoch  4/10 - loss == 11.39655013449986
Epoch  5/10 - loss == 10.663813003077919
Epoch  6/10 - loss == 9.9880895506637923
Epoch  7/10 - loss == 9.3649485545394704
Epoch  8/10 - loss == 8.790302999738083
Epoch  9/10 - loss == 8.2603833494932317
Epoch 10/10 - loss == 7.7717128910720641
[ 0.668142, 1.00053 ]

```

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/OneEpochUpdateLens.g

julia> Smooth = SkeletalCategoryOfSmoothMaps( )
SkeletalSmoothMaps

julia> Para = CategoryOfParametrisedMorphisms( Smooth )
CategoryOfParametrisedMorphisms( SkeletalSmoothMaps )

julia> Lenses = CategoryOfLenses( Smooth )
CategoryOfLenses( SkeletalSmoothMaps )

julia> f = Smooth.Power( 3 ) - Smooth.Power( 2 ) - Smooth.Constant([ 4 ])
ℝ^1 -> ℝ^1

julia> Display( f )
ℝ^1 -> ℝ^1
‣ x1 ^ 3 + (- x1 ^ 2) + - 4

julia> f = PreCompose( f, Smooth.Power( 2 ) )
ℝ^1 -> ℝ^1

julia> Display( f )
ℝ^1 -> ℝ^1

‣ (x1 ^ 3 + (- x1 ^ 2) + - 4) ^ 2

julia> f = MorphismConstructor( Para, Para.0, [ Smooth.1, f ], Para.1 )
ℝ^0 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^1

Underlying Morphism:
-------------------
ℝ^1 -> ℝ^1

julia> dummy_input = CreateContextualVariables( [ "theta" ] )
[ theta ]

julia> Display( f; dummy_input = dummy_input )
ℝ^0 -> ℝ^1 defined by:

Underlying Object:
-----------------
ℝ^1

Underlying Morphism:
-------------------
ℝ^1 -> ℝ^1

‣ (theta ^ 3 + (- theta ^ 2) + -4) ^ 2

julia> optimizer = Lenses.AdamOptimizer( :learning_rate = 0.01,
                        beta1 = 0.9, beta2 = 0.999, epsilon = 1.e-7 )
function( n ) ... end

julia> dummy_input = CreateContextualVariables( [ "t", "m", "v", "theta", "g" ] )
[ t, m, v, theta, g ]

julia> Display( optimizer( 1 ); dummy_input = dummy_input )
(ℝ^4, ℝ^4) -> (ℝ^1, ℝ^1) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^1

‣ theta

Put Morphism:
------------
ℝ^5 -> ℝ^4

‣ t + 1
‣ 0.9 * m + 0.1 * g
‣ 0.999 * v + 0.001 * g ^ 2
‣ theta + 0.01 / (1 - 0.999 ^ t) * ((0.9 * m + 0.1 * g) /
(1.e-07 + Sqrt( (0.999 * v + 0.001 * g ^ 2) / (1 - 0.999 ^ t) )))

julia> update_lens = OneEpochUpdateLens( f, optimizer, [ [ ] ], 1 )
(ℝ^4, ℝ^4) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^1

Put Morphism:
------------
ℝ^4 -> ℝ^4

julia> dummy_input = CreateContextualVariables( [ "t", "m", "v", "theta" ] )
[ t, m, v, theta ]

julia> Display( update_lens; dummy_input = dummy_input )
(ℝ^4, ℝ^4) -> (ℝ^1, ℝ^0) defined by:

Get Morphism:
------------
ℝ^4 -> ℝ^1

‣ (theta ^ 3 + (- theta ^ 2) + -4) ^ 2 / 1 / 1

Put Morphism:
------------
ℝ^4 -> ℝ^4

‣ t + 1
‣ 0.9 * m + 0.1 * (-1 * (1 * (2 * (theta ^ 3 + (- theta ^ 2) + -4) ^ 1 *
  (3 * theta ^ 2 + (- 2 * theta ^ 1)) * 1) * 1 * 1))
‣ 0.999 * v + 0.001 * (-1 * (1 * (2 * (theta ^ 3 + (- theta ^ 2) + -4) ^ 1 *
  (3 * theta ^ 2 + (- 2 * theta ^ 1)) * 1) * 1 * 1)) ^ 2
‣ theta + 0.01 / (1 - 0.999 ^ t) * ((0.9 * m + 0.1 *
  (-1 * (1 * (2 * (theta ^ 3 + (- theta ^ 2) + -4) ^ 1 * 
  (3 * theta ^ 2 + (- 2 * theta ^ 1)) * 1) * 1 * 1))) /
  (1.e-07 + Sqrt( (0.999 * v + 0.001 * (-1 * (1 * (2 *
  (theta ^ 3 + (- theta ^ 2) + -4) ^ 1 * (3 * theta ^ 2 + (- 2 * theta ^ 1)) * 1)
  * 1 * 1)) ^ 2) / (1 - 0.999 ^ t) )))

julia> Fit( update_lens, 10000, [ 1, 0, 0, 8 ]; verbose = false )
[ 10001, 4.11498e-13, 1463.45, 2. ]

julia> UnderlyingMorphism( f )( [ 2. ] )
[ 0. ]

```

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/Expressions.g

julia> dummy_input = CreateContextualVariables( [ "a", "b", "c" ] )
[ a, b, c ]

julia> AssignExpressions( dummy_input );

julia> e = Sin( a ) + Cos( b )
Sin( a ) + Cos( b )

julia> Diff( e, 1 )( dummy_input )
Cos( a )

julia> LazyDiff( e, 1 )( dummy_input )
Diff( [ "a", "b", "c" ], "(Sin(a))+(Cos(b))", 1 )( [ a, b, c ] )

julia> JacobianMatrixUsingPython( [ a*Cos(b)+Exp(c), a*b*c ], [ 1, 2, 3 ] )
[ [ "Cos(b)", "-a*Sin(b)", "Exp(c)" ], [ "b*c", "a*c", "a*b" ] ]

julia> JacobianMatrix(
          [ "a", "b", "c" ],
          [ "a*Cos(b)+Exp(c)", "a*b*c" ],
          [ 1, 2, 3 ] )(dummy_input)
[ [ Cos(b), (-a)*Sin(b), Exp(c) ], [ b*c, a*c, a*b ] ]

julia> SimplifyExpressionUsingPython(
          [ "a", "b" ],
          [ "Sin(a)^2 + Cos(a)^2", "Exp(Log(b))" ] )
[ "1", "b" ]

julia> LaTeXOutputUsingPython( e )
"\\sin[\\left(a \\right)] + \\cos[\\left(b \\right)]"

julia> AsCythonFunction( [[ "x", "y" ], [ "z" ]], ["f", "g"], ["x*y", "Sin(z)"] );

julia> """
        It will produce output similar to the following lines:
        $ cd /tmp/gaptempdirI6rq3l/
        $ python
        >>> from cython_functions import f, g
        >>> w == [ 2, 3 ] # || any other vector in R^2
        >>> f(w)
        6.0
        """;

```

```jldoctest AutoDocTests
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/Expressions.g

julia> sigmoid = Expression( [ "x" ], "Exp(x)/(1+Exp(x))" )
Exp( x ) / (1 + Exp( x ))

julia> sigmoid = AsFunction( sigmoid )
function( vec ) ... end

julia> sigmoid( [ 0 ] )
0.5

julia> points = List( 0.1 * (-20):(20), x -> [ x, sigmoid( [ x ] ) ] )
[ [ -2., 0.119203 ], [ -1.9, 0.130108 ], [ -1.8, 0.141851 ], [ -1.7, 0.154465 ],
  [ -1.6, 0.167982 ], [ -1.5, 0.182426 ], [ -1.4, 0.197816 ], [ -1.3, 0.214165 ],
  [ -1.2, 0.231475 ], [ -1.1, 0.24974 ], [ -1., 0.268941 ], [ -0.9, 0.28905 ],
  [ -0.8, 0.310026 ], [ -0.7, 0.331812 ],  [ -0.6, 0.354344 ], [ -0.5, 0.377541 ],
  [ -0.4, 0.401312 ], [ -0.3, 0.425557 ], [ -0.2, 0.450166 ], [ -0.1, 0.475021 ],
  [ 0., 0.5 ], [ 0.1, 0.524979 ], [ 0.2, 0.549834 ], [ 0.3, 0.574443 ],
  [ 0.4, 0.598688 ], [ 0.5, 0.622459 ], [ 0.6, 0.645656 ], [ 0.7, 0.668188 ],
  [ 0.8, 0.689974 ], [ 0.9, 0.71095 ], [ 1., 0.731059 ], [ 1.1, 0.75026 ],
  [ 1.2, 0.768525 ], [ 1.3, 0.785835 ], [ 1.4, 0.802184 ],  [ 1.5, 0.817574 ],
  [ 1.6, 0.832018 ], [ 1.7, 0.845535 ], [ 1.8, 0.858149 ], [ 1.9, 0.869892 ],
  [ 2., 0.880797 ] ]

julia> labels = List( points, point -> 0 );

julia> ScatterPlotUsingPython( points, labels; size = "100", action = "save" );

```
