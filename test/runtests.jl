using AdventOfCode
using Test

@testset "AdventOfCode.jl" begin
    @testset "AdventOfCode.jl/Types" begin
        using AdventOfCode.Types

        @testset "AdventOfCode.jl/Types/UnorderedPair" begin
            # Construction
            p = UnorderedPair(1, 2)
            @test p isa UnorderedPair{Int}
            @test p.a == 1
            @test p.b == 2

            # Equality is independent of order
            @test p == UnorderedPair(2, 1)
            @test p != UnorderedPair(1, 3)
            @test isequal(p, UnorderedPair(2, 1))

            # Repeated elements are permitted
            @test UnorderedPair(1, 1) == UnorderedPair(1, 1)
            @test UnorderedPair(1, 1) != p

            # Hashing is independent of order
            @test hash(p) == hash(UnorderedPair(2, 1))
            @test hash(p, UInt(42)) == hash(UnorderedPair(2, 1), UInt(42))

            # Dictionary keys
            D = Dict(p => 42)
            @test D[UnorderedPair(2, 1)] == 42
            D[UnorderedPair(2, 1)] = 69
            @test length(D) == 1
            @test D[p] == 69

            # Set membership
            S = Set([UnorderedPair(1, 2), UnorderedPair(2, 1)])
            @test length(S) == 1
            @test p ∈ S

            # Generic element types
            @test UnorderedPair("a", "b") == UnorderedPair("b", "a")

            # Special equality semantics
            @test isequal(UnorderedPair(NaN, 1.0), UnorderedPair(1.0, NaN))
            @test !isequal(UnorderedPair(-0.0, 1.0), UnorderedPair(0.0, 1.0))
            @test isequal(UnorderedPair(missing, 1), UnorderedPair(1, missing))

            # Iteration
            @test length(p) == 2
            @test eltype(p) == Int
            @test collect(p) == [1, 2]
            @test collect(UnorderedPair(1, 1)) == [1, 1]
            a, b = p
            @test (a, b) == (1, 2)
        end
    end

    @testset "AdventOfCode.jl/Multidimensional" begin
        using AdventOfCode.Multidimensional
        import AdventOfCode.Multidimensional: _is_cardinal, _direction_in_dims

        M3 = zeros(Int, 3, 3)
        M3[1, 2] = 69

        @testset "AdventOfCode.jl/Multidimensional/Cartesian" begin
            @test 𝟘(2) == CartesianIndex(0, 0)
            @test 𝟘(3) == CartesianIndex(0, 0, 0)
            @test 𝟘(4) == CartesianIndex{4}() - CartesianIndex{4}()
            @test abs(CartesianIndex(0, 2)) == CartesianIndex(0, 2)
            @test abs(CartesianIndex(-1, 2, -3, 4, -5)) == CartesianIndex(1, 2, 3, 4, 5)
        end

        @testset "AdventOfCode.jl/Multidimensional/Indexing" begin
            M1 = Array{Int}(undef, 3, 3)
            M2 = Array{Int}(undef, 3, 4, 5)
            @test hasindex(M1, CartesianIndex(2, 2))
            @test !hasindex(M1, CartesianIndex(4, 4))
            @test hasindex(M2, CartesianIndex(2, 3, 4))
            @test hasindex(M2, CartesianIndex(3, 4, 5))
            @test !hasindex(M2, CartesianIndex(4, 5, 6))
            @test tryindex(M3, CartesianIndex(1, 2)) == 69
            @test isnothing(tryindex(M3, CartesianIndex(4, 4)))


        end

        @testset "AdventOfCode.jl/Multidimensional/Indices" begin
            M1 = Array{Int}(undef, 3, 3)

            @testset "AdventOfCode.jl/Multidimensional/Indices/CartesianIndicesRowWise" begin
                # TODO: get `collect` and array comprehension working with `CartesianIndicesRowWise`
                I1 = []
                for i in CartesianIndicesRowWise(M1)
                    push!(I1, i)
                end

                I2 = collect(Base.Iterators.flatten((CartesianIndex(row_i, col_i) for
                                                     col_i in 1:length(row)) for
                                                    (row_i, row) in enumerate(eachrow(M1))),)
                @test I1 == I2
            end

            @testset "AdventOfCode.jl/Multidimensional/Indices/Boundaries" begin
                # Two-dimensional boundaries
                A = zeros(3, 4)
                @test boundary_indices(A, INDEX_ABOVE) == CartesianIndices((1:1, 1:4))
                @test boundary_indices(A, INDEX_BELOW) == CartesianIndices((3:3, 1:4))
                @test boundary_indices(A, INDEX_LEFT)  == CartesianIndices((1:3, 1:1))
                @test boundary_indices(A, INDEX_RIGHT) == CartesianIndices((1:3, 4:4))

                # One-dimensional boundaries
                A = zeros(5)
                @test boundary_indices(A, CartesianIndex(-1)) == CartesianIndices((1:1,))
                @test boundary_indices(A, CartesianIndex( 1)) == CartesianIndices((5:5,))

                # Three-dimensional boundaries
                A = zeros(3, 4, 5)
                @test boundary_indices(A, CartesianIndex(-1, 0, 0)) == CartesianIndices((1:1, 1:4, 1:5))
                @test boundary_indices(A, CartesianIndex(0, 1, 0)) == CartesianIndices((1:3, 4:4, 1:5))
                @test boundary_indices(A, CartesianIndex(0, 0, 1)) == CartesianIndices((1:3, 1:4, 5:5))

                # Singleton dimension
                A = zeros(1, 4)
                @test boundary_indices(A, INDEX_ABOVE) == CartesianIndices(A)
                @test boundary_indices(A, INDEX_BELOW) == CartesianIndices(A)

                # Empty arrays have no boundary indices
                A = zeros(0, 4)
                @test all(isempty(boundary_indices(A, d)) for d in cardinal_directions(2))

                # Invalid directions
                @test_throws ArgumentError boundary_indices(A, CartesianIndex(0, 0))
                @test_throws ArgumentError boundary_indices(A, CartesianIndex(1, 1))
                @test_throws ArgumentError boundary_indices(A, CartesianIndex(2, 0))
            end
        end

        @testset "AdventOfCode.jl/Multidimensional/Directions" begin
            @test typeof(INDEX_RIGHT) == Direction{2}
            @test INDEX_RIGHT == CartesianIndex(0, 1)
            @test INDEX_LEFT == CartesianIndex(0, -1)
            @test INDEX_UP == CartesianIndex(-1, 0)
            @test INDEX_DOWN == CartesianIndex(1, 0)
            ℝ²_cardinal_directions = CartesianIndex.(((-1, 0), (1, 0), (0, -1), (0, 1)))
            ℝ²_directions_no_origin = (
                ℝ²_cardinal_directions...,
                CartesianIndex.(((-1, -1), (-1, 1), (1, -1), (1, 1)))...,
            )
            ℝ²_cartesian_directions = (ℝ²_directions_no_origin..., CartesianIndex(0, 0))
            @test all(∈(ℝ²_cardinal_directions), cardinal_directions(2))
            @test all(∈(ℝ²_directions_no_origin), cartesian_directions(2))
            @test all(
                ∈(ℝ²_cartesian_directions), cartesian_directions(2; include_origin = true)
            )
            @test direction(CartesianIndex(0, 0)) == CartesianIndex(0, 0)
            @test direction(CartesianIndex(1, 10)) == CartesianIndex(1, 1)
            @test direction(CartesianIndex(-69, 0)) == CartesianIndex(-1, 0)
            @test all(sum(map(abs, Tuple(d))) == 1 for d in cardinal_directions(3))
            @test all(_is_cardinal(d) for d in cardinal_directions(3))
            @test all(_direction_in_dims(d; dims = :) for
                      d in cartesian_directions(2) if !_is_cardinal(d))
            for (d1, d2) in (
                (INDEX_RIGHT, INDEX_LEFT),
                (INDEX_UP, INDEX_DOWN),
                (INDEX_NORTH_EAST, INDEX_SOUTH_WEST),
                (INDEX_NORTH_WEST, INDEX_SOUTH_EAST),
            )
                @test opposite_direction(d1) == d2
                @test opposite_direction(d2) == d1
                @test rot180(d1) == d2
            end
            @test is_horizontal(INDEX_RIGHT)
            @test !is_vertical(INDEX_RIGHT)
            @test _direction_in_dims(INDEX_RIGHT, dims = 2)
            @test is_horizontal(INDEX_RIGHT) == isone(last(Tuple(INDEX_RIGHT)))
            @test is_vertical(INDEX_RIGHT) == isone(first(Tuple(INDEX_RIGHT)))
            @test !is_horizontal(INDEX_DOWN)
            @test is_vertical(INDEX_DOWN)
            @test _direction_in_dims(INDEX_DOWN, dims = 1)
            @test is_horizontal(INDEX_DOWN) == isone(last(Tuple(INDEX_DOWN)))
            @test is_vertical(INDEX_DOWN) == isone(first(Tuple(INDEX_DOWN)))
            @test is_diagonal(INDEX_NORTH_EAST)
            @test _direction_in_dims(INDEX_NORTH_EAST, dims = (1, 2))
            @test rotl90(INDEX_ABOVE) == INDEX_LEFT
            @test rotr90(INDEX_ABOVE) == INDEX_RIGHT
            @test rotl90(INDEX_BELOW) == INDEX_RIGHT
            @test rotr90(INDEX_BELOW) == INDEX_LEFT

            @testset "AdventOfCode.jl/Multidimensional/Directions/RotatingOffsets" begin
                d = CartesianIndex(3, -4)
                @test rotr90(d) == CartesianIndex(-4, -3)
                @test rotl90(d) == CartesianIndex(4, 3)
                @test rotl90(rotr90(d)) == d
                @test rotr90(rotr90(d)) == rot180(d)
            end
        end

        @testset "AdventOfCode.jl/Multidimensional/Adjacencies" begin
            @test n_cardinal_adjacencies(2) == 4
            @test n_cardinal_adjacencies(3) == 6
            @test n_faces(2) == 4
            @test n_faces(3) == 6
            @test n_adjacencies(2) == 8
            @test n_adjacencies(3) == 26
            i, j, k = CartesianIndex(3, 3), CartesianIndex(2, 2), CartesianIndex(2, 1)
            @test areadjacent(i, j)
            @test !areadjacent(i, k)
            @test M3[CartesianIndex{2}() + INDEX_RIGHT] == 69
            @test M3[CartesianIndex{2}() + 2INDEX_RIGHT + INDEX_LEFT] == 69
            indices1, indices2 = adjacent_cartesian_indices(M3, CartesianIndex{2}()),
            cartesian_adjacencies_with_indices(M3, CartesianIndex{2}())
            @test length(indices1) == length(indices2)
            for (a, (b, c)) in zip(indices1, indices2)
                @test a == b
                @test M3[a] == M3[b] == c
            end
        end
    end

    @testset "AdventOfCode.jl/Parsing" begin
        using AdventOfCode.Parsing

        # Integers
        s = "123...something 10 something 1 something else -1 1000 22 something else else -20"
        @test get_integers(s) == Int[123, 10, 1, 1, 1000, 22, 20]
        @test get_integers(s; negatives = true) == Int[123, 10, 1, -1, 1000, 22, -20]

        # Matrices
        p, fp = mktemp(; cleanup = false)
        A = permutedims(reshape(0:9, (5, 2)))
        write(fp, "01234\n")
        write(fp, "56789\n")
        close(fp)
        @test readlines_into_char_matrix(p) == only.(string.((A)))
        @test readlines_into_int_matrix(p) == A
        rm(p)
    end

    @testset "AdventOfCode.jl/Ranges" begin
        using AdventOfCode.Ranges

        @testset "AdventOfCode.jl/Ranges/RangeSet" begin
            Rs = [7:10, 1:5, 3:6, 15:17, 2:1]
            S = RangeSet(Rs)

            # Construction and equality
            @test S.ranges == [1:10, 15:17]
            @test S == RangeSet([1:10, 15:17])
            @test isempty(RangeSet())

            # Collection interface
            @test length(S) == 13
            @test 5 ∈ S && 12 ∉ S
            @test collect(S) == vcat(1:10, 15:17)

            # Construction does not modify or alias the input
            @test Rs == [7:10, 1:5, 3:6, 15:17, 2:1]
            empty!(Rs)
            @test length(S) == 13
        end

        @testset "AdventOfCode.jl/Ranges/Operations" begin
            A = RangeSet([1:10, 20:30])
            B = RangeSet([4:6, 8:23, 28:35])

            # Set operations
            @test A ∪ B == RangeSet(1:35)
            @test A ∩ B == RangeSet([4:6, 8:10, 20:23, 28:30])
            @test setdiff(A, B) == RangeSet([1:3, 7:7, 24:27])
            @test setdiff(B, A) == RangeSet([11:19, 31:35])

            # Operations with ordinary ranges
            r = 8:23
            @test A ∪ r == r ∪ A == RangeSet(1:30)
            @test A ∩ r == r ∩ A == RangeSet([8:10, 20:23])
            @test setdiff(A, r) == RangeSet([1:7, 24:30])
            @test setdiff(r, A) == RangeSet(11:19)

            # Empty sets and complete subtraction
            E = RangeSet()
            @test A ∪ E == A
            @test A ∩ E == E
            @test setdiff(A, E) == A
            @test setdiff(E, A) == E
            @test isempty(setdiff(A, A))
        end

        @testset "AdventOfCode.jl/Ranges/RangeSet" begin
            @testset "AdventOfCode.jl/Ranges/RangeSet/Mutation" begin
                S = RangeSet([1:3, 7:10])

                # Insert individual integers, including duplicates
                @test push!(S, 4) === S
                @test push!(S, 4) == RangeSet([1:4, 7:10])

                # Insert ranges and range sets
                @test union!(S, 5:6) == RangeSet(1:10)
                @test union!(S, RangeSet([8:12, 15:20])) ==
                    RangeSet([1:12, 15:20])

                # Union with itself
                @test union!(S, S) == RangeSet([1:12, 15:20])

                # Independent copies and emptying
                T = copy(S)
                @test empty!(T) === T
                @test isempty(T)
                @test S == RangeSet([1:12, 15:20])
            end

            @testset "AdventOfCode.jl/Ranges/RangeSet/Insertion" begin
                S = RangeSet([1:3, 5:7, 10:12, 15:17, 20:23])

                # Merge several existing ranges
                @test union!(S, 8:14) === S
                @test S == RangeSet([1:3, 5:17, 20:23])

                # Insert before, between, and after existing ranges
                union!(S, -3:-1)
                union!(S, 19:19)
                union!(S, 30:35)
                @test S == RangeSet([-3:-1, 1:3, 5:17, 19:23, 30:35])

                # Contained and empty ranges
                T = copy(S)
                union!(S, 6:10)
                union!(S, 2:1)
                @test S == T

                # Integer overflow
                m, M = typemin(Int), typemax(Int)
                S = RangeSet([(m+1):(m+2), (M-2):(M-1)])
                union!(S, m:m)
                union!(S, M:M)
                @test S == RangeSet([m:(m+2), (M-2):M])
            end
        end

        @testset "AdventOfCode.jl/Ranges/Consolidation" begin
            # Empty inputs and ranges
            @test isempty(consolidate_ranges(UnitRange{Int}[]))
            @test isempty(consolidate_ranges([2:1, 5:4]))
            @test consolidate_ranges([1:5]) == [1:5]

            # Unsorted, overlapping, adjacent, nested, duplicate, and empty ranges
            Rs = [3:8, -5:-1, 12:15, 0:3, 4:6, 3:8, 9:8]
            S = consolidate_ranges(Rs)
            @test S == [-5:8, 12:15]

            # Consolidation without merging adjacent ranges
            @test consolidate_ranges(Rs; adjacent = false) == [-5:-1, 0:8, 12:15]

            # Generic integer types
            Rs32 = [Int32(1):Int32(5), Int32(4):Int32(8)]
            @test consolidate_ranges(Rs32) isa Vector{UnitRange{Int32}}
            @test consolidate_ranges(Rs32) == [Int32(1):Int32(8)]

            # Integer overflow
            m, M = typemin(Int), typemax(Int)
            @test consolidate_ranges([m:m, (m+1):(m+2), (M-2):M, M:M]) ==
                [m:(m+2), (M-2):M]

            # Consolidation is idempotent and preserves the set of integers
            @test consolidate_ranges(S) == S
            @test Set(Iterators.flatten(Rs)) == Set(Iterators.flatten(S))

            # Mutation semantics
            T = copy(Rs)
            @test consolidate_ranges(Rs) == S
            @test Rs == T
            @test consolidate_ranges!(Rs) === Rs
            @test Rs == S
        end
    end

    @testset "AdventOfCode.jl/Geometry" begin
        using AdventOfCode.Geometry

        @testset "AdventOfCode.jl/Geometry/Points" begin
            a, b = CartesianIndex(1, 2), CartesianIndex(4, -2)

            @test manhattan_distance(a, b) == manhattan_distance(b, a) == 7
            @test euclidean_distance(a, b) == euclidean_distance(b, a) == 5
            @test iszero(manhattan_distance(a, a))
            @test iszero(euclidean_distance(a, a))

            # Higher dimensions
            a, b = CartesianIndex(0, 0, 0), CartesianIndex(1, 2, 2)

            @test manhattan_distance(a, b) == 5
            @test euclidean_distance(a, b) == 3

            # One dimension
            a, b = Point(-3), Point(5)

            @test manhattan_distance(a, b) == 8
            @test euclidean_distance(a, b) == 8.0

            # RationalPoint -> Point conversion
            @test lattice_point((2//1, -3//1)) == Point(2, -3)
            @test_throws InexactError lattice_point((1//2, 3//1))
        end

        @testset "AdventOfCode.jl/Geometry/LatticeDecomposition" begin
            @test lattice_decomposition(Point(12, -8)) ==
                (n = 4, step = Point(3, -2))

            @test lattice_decomposition(Point(0, 0)) ==
                (n = 0, step = Point(0, 0))
        end

        @testset "AdventOfCode.jl/Geometry/LatticeSteps" begin
            @test lattice_step(Point(12, -8)) == Point(3, -2)
            @test lattice_step(Point(0, 8)) == Point(0, 1)
            @test lattice_step(Point(3, 2)) == Point(3, 2)
            @test lattice_step(Point(0, 0)) == Point(0, 0)
            @test lattice_step(Point(-8)) == Point(-1)
            @test lattice_step(Point(6, -9, 12)) == Point(2, -3, 4)

            a, b = Point(1, 2), Point(7, 6)
            @test lattice_step(a, b) == -lattice_step(b, a) == Point(3, 2)
        end

        @testset "AdventOfCode.jl/Geometry/Midpoints" begin
            a, b = Point(1, 2), Point(5, 8)

            @test midpoint(a, b) == midpoint(b, a) == (3//1, 5//1)
            @test lattice_midpoint(a, b) == Point(3, 5)
            @test lattice_midpoint(a, a) == a

            @test midpoint(Point(-1), Point(0)) == (-1//2,)
            @test_throws InexactError lattice_midpoint(Point(-1), Point(0))

            @test lattice_midpoint(Point(0, 0, 0), Point(2, 4, 6)) == Point(1, 2, 3)
        end

        @testset "AdventOfCode.jl/Geometry/Orientation" begin
            a, b = Point(0, 0), Point(0, 2)

            @test cross2d(Point(0, 2), Point(3, 0)) == 6

            @test orientation(a, b, Point(2, 2)) == 1
            @test orientation(a, b, Point(-2, 2)) == -1
            @test orientation(a, b, Point(0, 4)) == 0

            @test iscollinear(a, b, Point(0, -4))
            @test !iscollinear(a, b, Point(1, 1))
            @test iscollinear(a, a, b)

            # Higher dimensions
            a, b = Point(0, 0, 0), Point(1, 2, 3)

            @test iscollinear(a, b, Point(-2, -4, -6))
            @test !iscollinear(a, b, Point(2, 4, 7))
        end

        @testset "AdventOfCode.jl/Geometry/Lines" begin
            a, b = Point(1, 2), Point(7, 6)

            L = Line(a, b)
            @test L.a == a
            @test L.step == Point(3, 2)
            @test_throws ArgumentError Line(a, a)

            S = LineSegment(a, b)
            @test S.a == a && S.b == b
            @test Line(S).step == L.step

            S = LineSegment(a, a)
            @test S.a == S.b

            @test Line(Point(0, 0, 0), Point(2, 4, 6)).step == Point(1, 2, 3)

            @testset "AdventOfCode.jl/Geometry/Lines/PointMembership" begin
                a, b = Point(0, 0), Point(6, 4)

                L = Line(a, b)
                S = LineSegment(a, b)

                @test Point(3, 2) ∈ L
                @test Point(9, 6) ∈ L
                @test Point(3, 3) ∉ L

                @test a ∈ S && b ∈ S
                @test Point(3, 2) ∈ S
                @test Point(9, 6) ∉ S
                @test Point(3, 3) ∉ S
                @test Point(3, 2) ∈ LineSegment(b, a)

                @test a ∈ LineSegment(a, a)
                @test b ∉ LineSegment(a, a)

                @test Point(1, 2, 3) ∈ LineSegment(Point(0, 0, 0), Point(2, 4, 6))
            end

            @testset "AdventOfCode.jl/Geometry/Lines/PointsOnLines" begin
                a, b = Point(1, 1), Point(5, 7)

                @test points_on_line(LineSegment(a, b)) ==
                    [a, Point(3, 4), b]

                @test points_on_line(LineSegment(a, a)) == [a]

                bounds = CartesianIndices((1:7, 1:5))
                L = Line(Point(3, 3), Point(5, 4))

                @test points_on_line(L, bounds) ==
                    [Point(1, 2), Point(3, 3), Point(5, 4), Point(7, 5)]

                @test isempty(points_on_line(Line(Point(8, 1), Point(8, 2)), bounds))

                # Negative displacement and bounds outside the positive orthant.
                bounds = CartesianIndices((-3:3, -2:2))
                L = Line(Point(5, -2), Point(3, -1))

                @test points_on_line(L, bounds) ==
                    [Point(3, -1), Point(1, 0), Point(-1, 1), Point(-3, 2)]
            end

            @testset "AdventOfCode.jl/Geometry/Lines/Intersection" begin
                S = LineSegment(Point(0, 0), Point(4, 4))

                # Proper intersection, shared endpoint and collinear overlap
                @test intersects(S, LineSegment(Point(0, 4), Point(4, 0)))
                @test intersects(S, LineSegment(Point(4, 4), Point(5, 2)))
                @test intersects(S, LineSegment(Point(6, 6), Point(2, 2)))

                # Disjoint segments and degenerate segments
                @test !intersects(S, LineSegment(Point(5, 5), Point(6, 6)))
                @test intersects(S, LineSegment(Point(2, 2), Point(2, 2)))
                @test !intersects(S, LineSegment(Point(2, 3), Point(2, 3)))

                # Infinite lines
                L = Line(S)
                @test intersects(L, Line(Point(0, 4), Point(4, 0)))
                @test intersects(L, Line(Point(5, 5), Point(6, 6)))
                @test !intersects(L, Line(Point(0, 1), Point(4, 5)))

                # Mixed representations
                T = LineSegment(Point(5, 5), Point(6, 5))
                @test intersects(L, T) && intersects(T, L)
                @test !intersects(S, T)

                @testset "AdventOfCode.jl/Geometry/Lines/UniqueIntersect" begin
                    L₁ = Line(Point(0, 0), Point(1, 1))
                    L₂ = Line(Point(0, 1), Point(1, 0))

                    @test intersection_point(L₁, L₂) == (1//2, 1//2)
                    @test isnothing(intersection_point(L₁, L₁))

                    S = LineSegment(Point(0, 0), Point(4, 4))

                    # Proper intersection
                    @test intersection_point(
                        S, LineSegment(Point(0, 4), Point(4, 0))
                    ) == (2//1, 2//1)

                    # Collinear segments sharing one endpoint
                    @test intersection_point(
                        S, LineSegment(Point(4, 4), Point(6, 6))
                    ) == (4//1, 4//1)

                    # Overlapping and disjoint segments
                    @test isnothing(intersection_point(
                        S, LineSegment(Point(2, 2), Point(6, 6))
                    ))
                    @test isnothing(intersection_point(
                        S, LineSegment(Point(5, 0), Point(5, 6))
                    ))

                    # Degenerate segment
                    @test intersection_point(
                        S, LineSegment(Point(2, 2), Point(2, 2))
                    ) == (2//1, 2//1)

                    # Mixed representations
                    @test intersection_point(L₂, S) == (1//2, 1//2)
                    @test isnothing(intersection_point(L₁, S))
                end

                @testset "AdventOfCode.jl/Geometry/Lines/IntersectionPoints" begin
                    S = LineSegment(Point(0, 0), Point(4, 4))

                    # Unique lattice intersection
                    @test points_of_intersection(
                        S, LineSegment(Point(0, 4), Point(4, 0))
                    ) == [Point(2, 2)]

                    # Unique non-lattice intersection
                    @test isempty(points_of_intersection(
                        S, LineSegment(Point(0, 1), Point(1, 0))
                    ))

                    # Collinear overlap
                    @test points_of_intersection(
                        S, LineSegment(Point(2, 2), Point(6, 6))
                    ) == [Point(2, 2), Point(3, 3), Point(4, 4)]

                    # Disjoint segments
                    @test isempty(points_of_intersection(
                        S, LineSegment(Point(5, 5), Point(6, 6))
                    ))

                    @test points_of_intersection(Line(S), S) == points_on_line(S)
                end
            end

            @testset "AdventOfCode.jl/Geometry/Lines/Rasterisation" begin
                a, b = Point(0, 0), Point(2, 4)
                S = LineSegment(a, b)

                @test rasterise_line(S) ==
                    [a, Point(0, 1), Point(1, 2), Point(1, 3), b]

                @test rasterise_line(LineSegment(b, a)) ==
                    reverse(rasterise_line(S))

                # Steep negative gradient
                @test rasterise_line(LineSegment(Point(0, 0), Point(4, -2))) ==
                    [Point(0, 0), Point(1, 0), Point(2, -1), Point(3, -1), Point(4, -2)]

                # Horizontal and degenerate segments
                @test rasterise_line(LineSegment(Point(0, 0), Point(0, 3))) ==
                    [Point(0, x) for x in 0:3]

                @test rasterise_line(LineSegment(a, a)) == [a]
            end
        end
    end
end
