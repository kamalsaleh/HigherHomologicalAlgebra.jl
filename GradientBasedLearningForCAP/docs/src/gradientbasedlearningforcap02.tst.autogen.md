
```jldoctest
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
