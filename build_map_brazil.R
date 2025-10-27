# Example: Generate Indonesia Air Pollution Rank Map

source("plot_gbd_rank_map.R")

# Define any split operations needed for Indonesia
# (adjust based on your actual data)
brazil_splits <- list(
  # Example: if you need to split combined regions
  list(
    original_name = "Piaui",
    split_names = c("Piauí")
  )
)

plot_gbd_rank_map(
  data_file = "data/brazil.csv",
  country_name = "Brazil",
  gbd_location_name = "Brazil",
  geounit_name = "Brazil",
  title_text = "**Ranking of air pollution risk factor in Brazil states**",
  subtitle_text = "Rank of air pollution among {n_risk_factors} GBD Level 2 risk factors by province. Health impacts are measured as DALY rate per 100,000 people.",
  rei_name = "Air pollution",
  split_operations = brazil_splits,
  scale = 1,
  width = 11,
  height = 8,
  legend_position = "right",
  legend_direction = "vertical"
)

