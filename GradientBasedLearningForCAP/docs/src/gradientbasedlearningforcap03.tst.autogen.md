
```jldoctest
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
