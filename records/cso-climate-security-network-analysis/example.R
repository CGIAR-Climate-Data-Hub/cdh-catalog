# Load the CSO network tables and look at Kenya's network. Base R only, reading the CSV copies.
# Run with: Rscript example.R

base <- "https://digital-atlas.s3.amazonaws.com/cdh/data/cso-climate-security-network-analysis"
nodes <- read.csv(file.path(base, "cso-network-analysis-nodes.csv"))
edges <- read.csv(file.path(base, "cso-network-analysis-edges.csv"))

# Most connected variables: weighted_degree is the node size in the CSO figures.
kenya_nodes <- nodes[nodes$iso3 == "KEN", ]
kenya_nodes <- kenya_nodes[order(-kenya_nodes$weighted_degree), ]
print(head(kenya_nodes[, c("variable_code", "category", "weighted_degree")], 5))

# Direct links between a climate and a conflict variable.
category <- setNames(kenya_nodes$category, kenya_nodes$variable_code)
kenya_edges <- edges[edges$iso3 == "KEN", ]
themes <- paste(category[kenya_edges$variable_1], category[kenya_edges$variable_2], sep = "-")
print(kenya_edges[themes %in% c("Climate-Conflict", "Conflict-Climate"), ])
