# Generate India Air Pollution Rank Map using generalized function
source("plot_gbd_rank_map.R")

# India specific split operations
india_splits <- list(
  list(
    original_name = "Jammu & Kashmir and Ladakh",
    split_names = c("Jammu and Kashmir", "Ladakh")
  ),
  list(
    original_name = "Other Union Territories",
    split_names = c("Puducherry", "Lakshadweep", "Andaman and Nicobar",
                   "Chandigarh", "Dadra and Nagar Haveli and Daman and Diu")
  )
)

plot_gbd_rank_map(
  data_file = "data/india.csv",
  country_name = "India",
  gbd_location_name = "India",
  geounit_name = "India",
  title_text = "**Air pollution is the #1 health risk in {states_rank_1} Indian states**",
  subtitle_text = "Rank of air pollution among {n_risk_factors} GBD Level 2 risk factors by state. Health impacts are measured as DALY rate per 100,000 people.",
  rei_name = "Air pollution",
  split_operations = india_splits,
  add_label = FALSE,
  scale = 1,
  width = 11,
  height = 12,
  legend_position = "right",
  legend_direction = "vertical"
)

