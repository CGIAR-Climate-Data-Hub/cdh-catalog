"""Kenya's climate-conflict-socio-economic network as a graph.

pip install pandas pyarrow networkx
"""

import networkx as nx
import pandas as pd

BASE = "https://digital-atlas.s3.amazonaws.com/cdh/data/cso-climate-security-network-analysis"
nodes = pd.read_parquet(f"{BASE}/cso-network-analysis-nodes.parquet")
edges = pd.read_parquet(f"{BASE}/cso-network-analysis-edges.parquet")

# One country at a time: each network was estimated separately. Strong links are short.
kenya = edges[edges.iso3 == "KEN"].copy()
kenya["distance"] = 1 / kenya.partial_correlation.abs()
graph = nx.from_pandas_edgelist(kenya, "variable_1", "variable_2", edge_attr=True)
category = nodes[nodes.iso3 == "KEN"].set_index("variable_code")["category"]

# Variables that most often sit on the strongest paths between the others.
print(pd.Series(nx.betweenness_centrality(graph, weight="distance")).nlargest(5))
# Strongest chain of links from a climate variable to conflict fatalities.
print(category[nx.shortest_path(graph, "AVG_CWDF", "FATALITIES", weight="distance")])
