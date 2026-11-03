# SPDX-License-Identifier: GPL-2.0-or-later
# GradientBasedLearningForCAP: Gradient Based Learning via Category Theory
#
# Implementations
#

##
@InstallValueConst( LIST_OF_GLOBAL_CONSTANT_EXPRESSIONS, [ ] );

##
DeclareRepresentation( "IsExpressionRep",
  FilterIntersection( IsExpression, IsAttributeStoringRep ), [ ] );

##
DeclareRepresentation( "IsConstantExpressionRep",
  FilterIntersection( IsConstantExpression, IsAttributeStoringRep ), [ ] );

##
@BindGlobal( "TypeOfExpression",
  NewType( NewFamily( "FamilyOfExpressions", IsObject ), IsExpressionRep ) );

##
@BindGlobal( "TypeOfConstantExpression",
  NewType( NewFamily( "FamilyOfConstantExpressions", IsObject ), IsConstantExpressionRep ) );

##
@InstallMethod( Expression,
          [ IsDenseList, IsString ],
  
  function ( variables, string )
    
    return ObjectifyWithAttributes( @rec( ), TypeOfExpression,
                Variables, variables,
                StringGAP, string );
    
end );

##
@InstallMethod( ConstantExpression,
          [ IsString ],
  
  function ( string )
    local constant;
    
    constant = ObjectifyWithAttributes( @rec( ), TypeOfConstantExpression,
                      Variables, [ ],
                      StringGAP, string );
    
    MakeReadWriteGlobal( string );
    
    if (IsBoundGlobal( string ))
        UnbindGlobal( string );
    end;
    
    CallFuncList( DeclareSynonym, [ string, constant ] );
    
    Add( LIST_OF_GLOBAL_CONSTANT_EXPRESSIONS, constant );
    
    return constant;
    
end );

##
#= comment for Julia
@InstallMethod( ViewString,
      [ IsExpression ],
  
  function ( e )
    local head, tail, str;
    
    head = @Concatenation( "function ( ", JoinStringsWithSeparator( Variables( e ), ", " ), " ) return " );
    
    tail = "; end";
    
    str = StringGAP( EvalString( @Concatenation( head, StringGAP( e ), tail ) ) );
    
    return str[(Length( head ) + 1):(Length( str ) - 5)];
    
end );
# =#

@InstallMethod( ViewString, [ IsExpression ], e -> StringGAP( e ) );

##
@InstallGlobalFunction( CreateContextualVariables,
  
  variables -> List( variables, var -> Expression( variables, var ) )
);

##
@InstallGlobalFunction( ConvertToConstantExpressions,
  
  constants -> List( constants, c -> Expression( c ) )
);

##
@InstallMethod( DummyInputStrings,
          [ IsString, IsInt ],
  
  function ( var, r )
    
    return List( (1):(r), i -> @Concatenation( var, StringGAP( i ) ) );
    
end );

##
@InstallMethod( DummyInput,
          [ IsString, IsInt ],
  
  function ( var, r )
    
    return CreateContextualVariables( DummyInputStrings( var, r ) );
    
end );

##
@InstallMethod( DummyInput,
          [ IsString, IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  function ( var, f )
    
    return DummyInput( var, RankOfObject( Source( f ) ) );
    
end );

##
@InstallMethod( DummyInput,
          [ IsMorphismInSkeletalCategoryOfSmoothMaps ],
  
  function ( f )
    
    return DummyInput( "x", f );
    
end );

##
@InstallGlobalFunction( AssignExpressions,
  
  function ( vars )
    local func;
    
    @Assert( 0, ForAll( vars, IsExpression ) );
    
    func =
      function ( e )
        local name;
        
        name = StringGAP( e );
        
        MakeReadWriteGlobal( name );
        
        CallFuncList( DeclareSynonym, [ name, e ] );
        
        return true;
        
    end;
    
    List( vars, e -> func( e ) );
    
    return;
    
end );

##
#= comment for Julia
@InstallMethod( AsFunction,
          [ IsDenseList, IsString ],
  
  function ( vars, str )
    
    return EvalString(
        @Concatenation(
          "function( vec )",
          SelectBasedOnCondition( Length( vars ) != 0, @Concatenation( " local ", JoinStringsWithSeparator( vars, ", " ), ";" ), " " ),
          @Concatenation( "@Assert( 0, IsDenseList( vec ) and Length( vec ) == ", StringGAP( Length( vars ) ), " );" ),
          @Concatenation( ListN( (1):(Length( vars )), i -> @Concatenation( vars[i], " = vec[", StringGAP( i ), "]; " ) ) ),
          @Concatenation( "return ", str, "; end" ) ) );
    
end );
# =#

@InstallMethod( AsFunction, [ IsDenseList, IsString ], ( vars, str ) -> AsFunctionFromString( vars, str ) );

##
@InstallMethod( AsFunction,
          [ IsExpression ],
  
  e -> AsFunction( Variables( e ), StringGAP( e ) )
);

##
@InstallMethod( CallFuncList,
      [ IsExpression, IsDenseList ],
  
  ( e, L ) -> AsFunction( e )( L[1] )
);

# in GAP, e( x ) calls CallFuncList; Julia needs a callable method
( e::IsExpression.abstract_type )( x )=CallFuncList( e, [ x ] )

##
@InstallMethod( Eval,
      [ IsExpression ],
  
  e -> EvalString( StringGAP( e ) )
);

##
@InstallMethod( Eval,
      [ IsDenseList ],
  
  l -> List( l, Eval )
);

## Apply Functions on Expressions
##

for op in [ "Sin", "Cos", "Tan", "Cot", "Tanh", "Coth", "Log", "Exp", "Sqrt", "Square", "AbsoluteValue", "SignFloat", "Relu" ]
  
  ##
  InstallOtherMethod( EvalString( op ),
        [ IsExpression ],
    
    EvalString( ReplacedString( "e -> Expression( Variables( e ), @Concatenation( \"op\", \"(\", StringGAP( e ), \")\" ) )", "op", op ) )
  );
  
end;

## Operations on Expressions

##
@InstallMethod( ZeroImmutable,
        [ IsExpression ],
  
  a -> Expression( Variables( a ), "0" )
);

##
@InstallMethod( AdditiveInverseMutable,
        [ IsExpression ],
  
  a -> Expression( Variables( a ), @Concatenation( "-(", StringGAP( a ), ")" ) )
);

@InstallMethod( +, [ IsExpression, IsExpression ], ( a, b ) -> Expression( Unique( @Concatenation( Variables( a ), Variables( b ) ) ), @Concatenation( "(", StringGAP( a ), ")+(", StringGAP( b ), ")" ) ) );
@InstallMethod( +, [ IsFloat, IsExpression ], ( a, b ) -> Expression( Variables( b ), ViewString( a ) ) + b );
@InstallMethod( +, [ IsExpression, IsFloat ], ( a, b ) -> a + Expression( Variables( a ), ViewString( b ) ) );
@InstallMethod( +, [ IsRat, IsExpression ], ( a, b ) -> Expression( Variables( b ), StringGAP( a ) ) + b );
@InstallMethod( +, [ IsExpression, IsRat ], ( a, b ) -> a + Expression( Variables( a ), StringGAP( b ) ) );
@InstallMethod( +, [ IsDenseList, IsExpression ], ( l, b ) -> List( l, a -> a + b ) );
@InstallMethod( +, [ IsExpression, IsDenseList ], ( a, l ) -> List( l, b -> a + b ) );

@InstallMethod( -, [ IsExpression, IsExpression ], ( a, b ) -> Expression( Unique( @Concatenation( Variables( a ), Variables( b ) ) ), @Concatenation( "(", StringGAP( a ), ")-(", StringGAP( b ), ")" ) ) );
@InstallMethod( -, [ IsFloat, IsExpression ], ( a, b ) -> Expression( Variables( b ), ViewString( a ) ) - b );
@InstallMethod( -, [ IsExpression, IsFloat ], ( a, b ) -> a - Expression( Variables( a ), ViewString( b ) ) );
@InstallMethod( -, [ IsRat, IsExpression ], ( a, b ) -> Expression( Variables( b ), StringGAP( a ) ) - b );
@InstallMethod( -, [ IsExpression, IsRat ], ( a, b ) -> a - Expression( Variables( a ), StringGAP( b ) ) );
@InstallMethod( -, [ IsDenseList, IsExpression ], ( l, b ) -> List( l, a -> a - b ) );
@InstallMethod( -, [ IsExpression, IsDenseList ], ( a, l ) -> List( l, b -> a - b ) );

@InstallMethod( *, [ IsExpression, IsExpression ], ( a, b ) -> Expression( Unique( @Concatenation( Variables( a ), Variables( b ) ) ), @Concatenation( "(", StringGAP( a ), ")*(", StringGAP( b ), ")" ) ) );
@InstallMethod( *, [ IsFloat, IsExpression ], ( a, b ) -> Expression( Variables( b ), ViewString( a ) ) * b );
@InstallMethod( *, [ IsExpression, IsFloat ], ( a, b ) -> a * Expression( Variables( a ), ViewString( b ) ) );
@InstallMethod( *, [ IsRat, IsExpression ], ( a, b ) -> Expression( Variables( b ), StringGAP( a ) ) * b );
@InstallMethod( *, [ IsExpression, IsRat ], ( a, b ) -> a * Expression( Variables( a ), StringGAP( b ) ) );
@InstallMethod( *, [ IsDenseList, IsExpression ], ( l, b ) -> List( l, a -> a * b ) );
@InstallMethod( *, [ IsExpression, IsDenseList ], ( a, l ) -> List( l, b -> a * b ) );

@InstallMethod( /, [ IsExpression, IsExpression ], ( a, b ) -> Expression( Unique( @Concatenation( Variables( a ), Variables( b ) ) ), @Concatenation( "(", StringGAP( a ), ")/(", StringGAP( b ), ")" ) ) );
@InstallMethod( /, [ IsFloat, IsExpression ], ( a, b ) -> Expression( Variables( b ), ViewString( a ) ) / b );
@InstallMethod( /, [ IsExpression, IsFloat ], ( a, b ) -> a / Expression( Variables( a ), ViewString( b ) ) );
@InstallMethod( /, [ IsRat, IsExpression ], ( a, b ) -> Expression( Variables( b ), StringGAP( a ) ) / b );
@InstallMethod( /, [ IsExpression, IsRat ], ( a, b ) -> a / Expression( Variables( a ), StringGAP( b ) ) );
@InstallMethod( /, [ IsDenseList, IsExpression ], ( l, b ) -> List( l, a -> a / b ) );
@InstallMethod( /, [ IsExpression, IsDenseList ], ( a, l ) -> List( l, b -> a / b ) );

@InstallMethod( ^, [ IsExpression, IsExpression ], ( a, b ) -> Expression( Unique( @Concatenation( Variables( a ), Variables( b ) ) ), @Concatenation( "(", StringGAP( a ), ")^(", StringGAP( b ), ")" ) ) );
@InstallMethod( ^, [ IsFloat, IsExpression ], ( a, b ) -> Expression( Variables( b ), ViewString( a ) ) ^ b );
@InstallMethod( ^, [ IsExpression, IsFloat ], ( a, b ) -> a ^ Expression( Variables( a ), ViewString( b ) ) );
@InstallMethod( ^, [ IsRat, IsExpression ], ( a, b ) -> Expression( Variables( b ), StringGAP( a ) ) ^ b );
@InstallMethod( ^, [ IsExpression, IsRat ], ( a, b ) -> a ^ Expression( Variables( a ), StringGAP( b ) ) );
@InstallMethod( ^, [ IsDenseList, IsExpression ], ( l, b ) -> List( l, a -> a ^ b ) );
@InstallMethod( ^, [ IsExpression, IsDenseList ], ( a, l ) -> List( l, b -> a ^ b ) );

# Julia integers are not IsRat, but in GAP every integer is a rational
for op in [ +, -, *, /, ^ ]
    @eval ( ::typeof( $op ) )( a::IntegerOrRational, b::IsExpression.abstract_type )=$op( AsBigRational( a ), b )
    @eval ( ::typeof( $op ) )( a::IsExpression.abstract_type, b::IntegerOrRational )=$op( a, AsBigRational( b ) )
end
( ::typeof( - ) )( a::IsExpression.abstract_type )=AdditiveInverseMutable( a )
