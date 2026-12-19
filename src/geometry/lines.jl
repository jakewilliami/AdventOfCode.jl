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
