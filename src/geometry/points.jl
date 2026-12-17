export Point
export manhattan_distance, euclidean_distance

const Point{N} = CartesianIndex{N} where {N}

# Manhattan (L₁) distance between two points.
manhattan_distance(a::CartesianIndex{N}, b::CartesianIndex{N}) where {N} =
    sum(abs, Tuple(a - b))

# Euclidean (L₂) distance between two points.
euclidean_distance(a::CartesianIndex{N}, b::CartesianIndex{N}) where {N} =
    hypot(Tuple(a - b)...)
