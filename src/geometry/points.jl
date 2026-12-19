export Point
export manhattan_distance, euclidean_distance
export lattice_step
export midpoint, lattice_midpoint

const Point{N} = CartesianIndex{N} where {N}

# Manhattan (L₁) distance between two points.
manhattan_distance(a::CartesianIndex{N}, b::CartesianIndex{N}) where {N} =
    sum(abs, Tuple(a - b))

# Euclidean (L₂) distance between two points.
euclidean_distance(a::CartesianIndex{N}, b::CartesianIndex{N}) where {N} =
    hypot(Tuple(a - b)...)

# Find the smallest integer step along the given displacement, preserving its direction.
# This is kind of like finding the gradient.
function lattice_step(δ::CartesianIndex{N}) where {N}
    n = gcd(Tuple(δ)...)
    iszero(n) && return δ

    return CartesianIndex(map(x -> x ÷ n, Tuple(δ)))
end

# You can find the smallest step from a towards b preserving gradient, such that the
# displacement between these points is an integer multiple if this step/offeset
lattice_step(a::Point{N}, b::Point{N}) where {N} =
    lattice_step(b - a)

# Compute the exact midpoint between two points.  Returns an NTuple{N, Rational{Int}}.
#
# See implementation:
#   github.com/jakewilliami/advent-of-code/blob/1a624a67/2026/day07/day07.jl#L119
midpoint(a::Point{N}, b::Point{N}) where {N} = Tuple(a + b) .// 2

# Compute the midpoint as a lattice point, requiring integral coordinates.  This will
# throw an InexactError if any coordinate of the midpoint is not integral.
lattice_midpoint(a::Point{N}, b::Point{N}) where {N} =
    Point(Int.(midpoint(a, b)))
