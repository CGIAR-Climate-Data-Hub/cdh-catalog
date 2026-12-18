"""Load the CSO network tables and look at Kenya's network.

  pip install pandas pyarrow
  python example.py
"""

import pandas as pd

BASE = "https://digital-atlas.s3.amazonaws.com/cdh/data/cso-climate-security-network-analysis"
nodes = pd.read_parquet(f"{BASE}/cso-network-analysis-nodes.parquet")
edges = pd.read_parquet(f"{BASE}/cso-network-analysis-edges.parquet")

# Most connected variables: weighted_degree is the node size in the CSO figures.
kenya_nodes = nodes[nodes.iso3 == "KEN"]
print(kenya_nodes.nlargest(5, "weighted_degree")[["variable_code", "category", "weighted_degree"]])

# Direct links between a climate and a conflict variable.
category = kenya_nodes.set_index("variable_code")["category"]
kenya_edges = edges[edges.iso3 == "KEN"]
themes = kenya_edges.variable_1.map(category) + "-" + kenya_edges.variable_2.map(category)
print(kenya_edges[themes.isin(["Climate-Conflict", "Conflict-Climate"])])
