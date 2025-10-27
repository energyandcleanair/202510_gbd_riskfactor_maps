# Example: Generate South Africa Air Pollution Rank Map

source("plot_gbd_rank_map.R")

# Define any split operations needed for South Africa
# (adjust based on your actual data)
southafrica_splits <- list(
  list(
    original_name = "North-West",
    split_names = c("North West")
  )
)

plot_gbd_rank_map(
  data_file = "data/southafrica.csv",
  country_name = "South_Africa",
  gbd_location_name = "South Africa",
  geounit_name = "South Africa",
  title_text = "**Ranking of air pollution risk factor in South Africa provinces**",
  subtitle_text = "Rank of air pollution among {n_risk_factors} GBD Level 2 risk factors by province. Health impacts are measured as DALY rate per 100,000 people.",
  rei_name = "Air pollution",
  split_operations = southafrica_splits,
  crop_bbox = c(xmin = 15, ymin = -35, xmax = 35, ymax = -20.5),
  add_label = F,
  scale = 1,
  width = 10.5,
  height = 8,
  legend_position = "right",
  legend_direction = "vertical"
)

