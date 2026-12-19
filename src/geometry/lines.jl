export Line, LineSegment

# An infinite line defined by a point and a primitive integer displacement:
#
#   L = {a + td : t ∈ ℝ}
struct Line{N}
    a::Point{N}
    step::CartesianIndex{N}

    function Line(a::Point{N}, b::Point{N}) where {N}
        a == b && throw(ArgumentError("A line requires two distinct points"))

        return new{N}(a, lattice_step(a, b))
    end
end

# A finite line segment bounded by its two endpoints
struct LineSegment{N}
    a::Point{N}
    b::Point{N}
end

# Get the line from a line segment
Line(L::LineSegment) = Line(L.a, L.b)

# A point belongs to an infinite line if it is collinear with any two distinct points on
# that line
Base.in(p::Point{N}, L::Line{N}) where {N} =
    iscollinear(L.a, L.a + L.step, p)

# A point belongs to a line segment if it is collinear with its endpoints *and* it lies
# within the line's bounds
#
# See implementation:
#   - http://www.dcs.gla.ac.uk/~pat/52233/slides/Geometry1x1.pdf
#   - github.com/jakewilliami/advent-of-code/blob/ad0740ed/2021/day05/day05.rs#L215-L220
function Base.in(p::Point{N}, L::LineSegment{N}) where {N}
    iscollinear(L.a, L.b, p) || return false

    return all(
        min(L.a[k], L.b[k]) <= p[k] <= max(L.a[k], L.b[k])
        for k in 1:N
    )
end
