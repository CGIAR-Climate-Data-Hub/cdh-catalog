# Kenya's climate-conflict-socio-economic network as a graph. Needs the arrow and igraph packages.
library(arrow)
library(igraph)

base <- "https://digital-atlas.s3.amazonaws.com/cdh/data/cso-climate-security-network-analysis"
nodes <- read_parquet(file.path(base, "cso-network-analysis-nodes.parquet"))
edges <- read_parquet(file.path(base, "cso-network-analysis-edges.parquet"))

# One country at a time: each network was estimated separately. Strong links are short.
kenya <- graph_from_data_frame(
  edges[edges$iso3 == "KEN", c("variable_1", "variable_2", "partial_correlation")],
  directed = FALSE,
  vertices = nodes[nodes$iso3 == "KEN", c("variable_code", "category")]
)
distance <- 1 / abs(E(kenya)$partial_correlation)

# Variables that most often sit on the strongest paths between the others.
print(head(sort(betweenness(kenya, weights = distance), decreasing = TRUE), 5))
# Strongest chain of links from a climate variable to conflict fatalities.
path <- shortest_paths(kenya, "AVG_CWDF", "FATALITIES", weights = distance)$vpath[[1]]
print(setNames(V(kenya)$category[path], names(path)))
