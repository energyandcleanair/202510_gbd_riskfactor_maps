# Generalized Function for GBD Risk Factor Rank Maps
# Can be used for any country by specifying parameters

library(ggplot2)
library(dplyr)
library(stringr)
library(readr)
library(sf)
library(rnaturalearth)
library(rcrea)
library(ggtext)
library(marquee)
library(purrr)
library(glue)
library(RColorBrewer)
library(tidyr)

plot_gbd_rank_map <- function(
  data_file,
  country_name,
  gbd_location_name,
  geounit_name,
  country_map_sf = NULL,
  title_text,
  subtitle_text = NULL,
  rei_name = "Air pollution",
  output_file = NULL,
  split_operations = NULL,
  combine_operations = NULL,
  add_label = FALSE,
  crop_bbox = NULL,
  scale = 1,
  width = 11,
  height = 12,
  legend_position = "right",
  legend_direction = "vertical",
  increase_plot_margin_around_logo = FALSE
) {

  # Default output file name
  if (is.null(output_file)) {
    clean_name <- tolower(gsub(" ", "", country_name))
    output_file <- paste0("results/maps/", clean_name, "_rank_map.png")
  }

  # Read data
  cat("Reading data from:", data_file, "\n")
  data <- read_csv(data_file, show_col_types = FALSE)

  # Clean data
  data <- data %>%
    mutate(
      rei_name = str_trim(rei_name),
      location_name = str_trim(location_name)
    ) %>%
    filter(metric_name == "Rate")

  # Track original location count
  original_gbd_locations <- nrow(data %>% distinct(location_name))

  # Apply split operations if provided
  if (!is.null(split_operations)) {
    for (op in split_operations) {
      cat("Splitting:", op$original_name, "into:", paste(op$split_names, collapse = ", "), "\n")
      data <- bind_rows(
        data %>% filter(location_name != op$original_name),
        data %>% filter(location_name == op$original_name) %>%
          select(-c(location_name)) %>%
          tidyr::crossing(location_name = op$split_names)
      )
    }
  }

  # Get state list (excluding country and Others)
  states <- unique(data$location_name)
  states <- states[states != gbd_location_name]

  # Filter out "Other" territories if they exist
  states <- states[!grepl("^Other", states)]

  # Calculate air pollution ranking for each state
  state_rankings <- data.frame()

  for (state in states) {
    # Get all risk factors for this state and calculate ranking
    state_data <- data %>%
      filter(location_name == state) %>%
      group_by(rei_name) %>%
      summarise(val = mean(val), .groups = 'drop') %>%  # Average if duplicates
      arrange(desc(val))

    ap_rank <- which(state_data$rei_name == rei_name)
    ap_value <- state_data %>%
      filter(rei_name == rei_name) %>%
      pull(val)

    if (length(ap_rank) > 0 && length(ap_value) > 0) {
      state_rankings <- rbind(
        state_rankings,
        data.frame(
          state = state,
          rank = ap_rank[1],
          value = ap_value[1]
        )
      )
    }
  }

  # Generate legend labels automatically
  rank_counts_table <- table(state_rankings$rank)
  max_rank <- max(state_rankings$rank)

  # Create labels with proper counts (fill with 0 for ranks without data)
  counts_for_ranks <- sapply(1:max_rank, function(r) {
    count <- rank_counts_table[as.character(r)]
    ifelse(is.na(count), 0, as.numeric(count))
  })

  # Create labels with proper singular/plural
  labels_rank <- paste0(
    "Rank #", 1:max_rank, " (",
    counts_for_ranks,
    " ",
    ifelse(counts_for_ranks == 1, "region", "regions"),
    ")"
  )
  names(labels_rank) <- paste0("Rank #", 1:max_rank)

  # Load geographic boundaries
  if (!is.null(country_map_sf)) {
    country_map <- country_map_sf
    cat("Using provided sf map with", nrow(country_map), "region boundaries\n")
  } else {
    cat("Loading", geounit_name, "state boundaries...\n")
    country_map <- ne_states(geounit = geounit_name, returnclass = "sf")
    cat("Loaded", nrow(country_map), "region boundaries\n")
  }

  # Ensure valid geometries
  suppressWarnings({
    country_map <- sf::st_make_valid(country_map)
  })

  # Apply crop if specified
  if (!is.null(crop_bbox)) {
    cat("Cropping map to bbox:", paste(crop_bbox, collapse = ", "), "\n")
    crop_polygon <- st_as_sfc(st_bbox(crop_bbox, crs = st_crs(country_map)))
    country_map <- country_map %>%
      st_crop(crop_bbox)
    cat("Cropped to", nrow(country_map), "region boundaries\n")
  }

  # Apply combine operations if specified
  if (!is.null(combine_operations) && length(combine_operations) > 0) {
    for (combine_op in combine_operations) {
      original_name <- combine_op$original_name
      regions_to_combine <- combine_op$combine_names

      cat("Combining regions into:", original_name, "\n")

      # Get the regions to combine
      regions_to_merge <- country_map %>%
        filter(name %in% regions_to_combine)

      if (nrow(regions_to_merge) > 0) {
        # Combine geometries using st_union
        combined_geometry <- regions_to_merge %>%
          st_union()

        # Create a new sf object with the combined geometry
        combined_region <- regions_to_merge[1, ] %>%
          mutate(name = original_name)

        # Update the geometry
        st_geometry(combined_region) <- combined_geometry %>%
          st_sfc(crs = st_crs(country_map))

        # Remove the individual regions and add the combined one
        country_map <- country_map %>%
          filter(!name %in% regions_to_combine) %>%
          bind_rows(combined_region)

        cat("Combined", nrow(regions_to_merge), "regions into", original_name, "\n")
      }
    }
    cat("Map now has", nrow(country_map), "regions\n")
  }

  # Join with map data
  state_mapping <- state_rankings %>%
    mutate(map_name = state)

  country_map <- country_map %>%
    left_join(state_mapping, by = c("name" = "map_name"))

  # Debug info
  cat("\n=== Matching Check ===\n")
  cat("Total regions in shapefile:", length(unique(country_map$name)), "\n")
  cat("Regions with rank data:", sum(!is.na(country_map$rank)), "\n")
  cat("Regions without rank data:", sum(is.na(country_map$rank)), "\n")

  # Show map regions without GBD data
  map_without_gbd <- country_map %>%
    filter(is.na(rank)) %>%
    pull(name) %>%
    unique()
  cat("\nMap regions WITHOUT GBD data:\n")
  if (length(map_without_gbd) > 0) {
    cat(paste(map_without_gbd, collapse = ", "), "\n")
  } else {
    cat("(none)\n")
  }

  # Show GBD regions without map matches
  gbd_without_map <- setdiff(state_rankings$state, country_map$name)
  cat("\nGBD regions WITHOUT map matches:\n")
  if (length(gbd_without_map) > 0) {
    cat(paste(gbd_without_map, collapse = ", "), "\n")
  } else {
    cat("(none)\n")
  }

  # Create rank categories
  # Ensure all rank categories exist in the factor, even for ranks with 0 regions
  all_rank_levels <- paste0("Rank #", 1:max_rank)
  country_map <- country_map %>%
    mutate(
      rank_category = ifelse(is.na(rank), NA_character_, paste0("Rank #", rank)),
      rank_category = factor(rank_category, levels = all_rank_levels)
    )

  # Add dummy rows for ranks that don't exist in the data (so ggplot shows their colors)
  # Get unique rank categories that actually exist
  existing_ranks <- unique(na.omit(country_map$rank_category))
  missing_ranks <- setdiff(all_rank_levels, existing_ranks)

  if (length(missing_ranks) > 0) {
    # Create a tiny off-map point for each missing rank
    for (rank_lvl in missing_ranks) {
      # Create a dummy region with an off-map polygon (far away from the country)
      bbox <- st_bbox(country_map)
      dummy_row <- country_map[1, ] %>%
        mutate(
          name = rank_lvl,
          rank = as.numeric(gsub("Rank #", "", rank_lvl)),
          rank_category = factor(rank_lvl, levels = all_rank_levels),
          geometry = sf::st_multipolygon()  %>%
            st_sfc(crs = st_crs(country_map))
        )

      country_map <- bind_rows(country_map, dummy_row)
    }
  }

  # Count how many regions have each rank (including 0)
  rank_counts <- table(state_rankings$rank)
  cat("\nRegions per rank:\n")
  for (r in 1:max_rank) {
    count <- rank_counts[as.character(r)]
    if (!is.na(count) && count > 0) {
      cat("  Rank #", r, ": ", count, "\n")
    } else {
      cat("  Rank #", r, ": 0\n")
    }
  }

  # Calculate summary stats for title and subtitle
  states_rank_1 <- sum(state_rankings$rank == 1, na.rm = TRUE)
  states_rank_2 <- sum(state_rankings$rank == 2, na.rm = TRUE)
  states_rank_3 <- sum(state_rankings$rank == 3, na.rm = TRUE)
  total_regions <- nrow(state_rankings)

  # Count number of GBD risk factors
  n_risk_factors <- length(unique(data$rei_name))

  # Use glue to substitute variables in title_text
  title_text <- glue(title_text)

  if (is.null(subtitle_text)) {
    subtitle_text <- sprintf(
      "Air pollution ranks #1 in %d regions, #2 in %d regions, #3 in %d regions | Average rank: %.1f",
      states_rank_1, states_rank_2, states_rank_3, mean(state_rankings$rank)
    )
  } else {
    # Substitute {n_risk_factors} if present in subtitle_text
    subtitle_text <- glue(subtitle_text)
  }

  # Create caption
  map_regions <- length(unique(state_rankings$state))
  # Use explicit Unicode bullet to avoid encoding issues in some devices/locales
  risk_factors_text <- paste("Risk factors include:", paste(unique(data$rei_name), collapse = " \u2022 "))

  # Filter out "splits" that are actually just renamings (length == 1)
  actual_splits <- if (!is.null(split_operations) && length(split_operations) > 0) {
    Filter(function(x) length(x$split_names) > 1, split_operations)
  } else {
    NULL
  }

  # Only include processing note if there are actual splits
  processing_note <- ""
  if (!is.null(actual_splits) && length(actual_splits) > 0) {
    split_details <- paste(sapply(actual_splits, function(x) {
      paste0(x$original_name, " into ", length(x$split_names), " regions")
    }), collapse = "; ")
    processing_note <- sprintf("GBD data contained %d locations, expanded to %d map regions by splitting: %s.  \n",
                               original_gbd_locations, map_regions, split_details)
  }

  data_source_text <- "Global Burden of Disease Study 2023 Results, Institute for Health Metrics and Evaluation (IHME), 2024."

  caption_text <- paste0(
    "**Note:** ",
    risk_factors_text, ". ",
    processing_note,
    "**Data source:** ", data_source_text
  )

  # Create color scale using RColorBrewer
  # Always use the full dark red to light yellow range, regardless of number of ranks
  # Reverse the palette so rank 1 (worst) gets darkest color
  colors <- colorRampPalette(brewer.pal(9, "YlOrRd"))(max_rank)
  colors <- rev(colors)

  # Prepare labels if requested
  if (add_label) {
    country_map_labels <- country_map %>%
      filter(!is.na(rank) & !str_detect(name, "^Rank #")) %>%
      mutate(
        centroid = st_centroid(geometry),
        lon = map_dbl(centroid, ~st_coordinates(.x)[1]),
        lat = map_dbl(centroid, ~st_coordinates(.x)[2])
      ) %>%
      as.data.frame()
  }

  # Create the map
  p <- ggplot(country_map) +
    geom_sf(aes(fill = rank_category), color = "white", linewidth = 0.5)

  # Add labels if requested
  if (add_label) {
    p <- p + geom_text(
      data = country_map_labels,
      aes(x = lon, y = lat, label = name),
      size = 2,
      color = "black",
      check_overlap = FALSE
    )
  }

  # Auto-adjust legend sizing continuously based on number of ranks
  # Scale between 4 ranks (large) and 20 ranks (small)
  # Key size: 1.2cm (4 ranks) to 0.5cm (20 ranks)
  # Text size: 10pt (4 ranks) to 7pt (20 ranks)
  if (max_rank >= 4) {
    # Linear interpolation
    legend_key_size_cm <- 1.2 - (1.2 - 0.5) * ((max_rank - 4) / (20 - 4))
    legend_key_size_cm <- max(legend_key_size_cm, 0.5)  # Minimum 0.5cm
    legend_key_size <- unit(legend_key_size_cm, "cm")

    legend_text_size <- 10 - (10 - 7) * ((max_rank - 4) / (20 - 4))
    legend_text_size <- max(legend_text_size, 7)  # Minimum 7pt
    legend_text_size <- as.integer(legend_text_size)

    # Respect user's legend.direction to determine ncol/nrow
    if (legend_direction == "horizontal") {
      legend_columns <- ceiling(max_rank / 6)  # Roughly 6 items per row
    } else {
      legend_columns <- NULL
    }
  } else {
    # For ranks < 4, use default large sizes
    legend_key_size <- unit(1.2, "cm")
    legend_text_size <- 10
    legend_columns <- NULL
  }

  p <- p + scale_fill_manual(
      values = setNames(colors, paste0("Rank #", 1:max_rank)),
      name = NULL,
      labels = labels_rank,
      na.value = "grey90",
      drop = FALSE,
      guide = if(!is.null(legend_columns) && legend_direction == "horizontal") {
        guide_legend(ncol = legend_columns, byrow = TRUE)
      } else {
        "legend"
      }
    ) +
    labs(
      title = title_text,
      subtitle = subtitle_text,
      caption = caption_text,
      fill = NULL
    ) +
    rcrea::theme_crea_new() +
    theme(
      legend.position = legend_position,
      legend.direction = legend_direction,
      legend.key.height = legend_key_size,
      legend.key.width = legend_key_size,
      legend.text = element_text(size = legend_text_size),
      axis.text.x = element_blank(),
      axis.text.y = element_blank(),
      axis.ticks = element_blank(),
      panel.grid = element_blank(),
      panel.grid.major = element_blank(),
      panel.grid.minor = element_blank(),
      panel.border = element_blank(),
      plot.margin = margin(t = 10, r = 0, b = 10, l = 0),
      legend.margin = margin(l = 0, r = 0),
      legend.box.margin = margin(l = 0, r = 0),
      # plot.background = element_rect(fill = "lightblue", color = "red", linewidth = 2),
      # panel.background = element_rect(fill = "yellow"),
      # legend.background = element_rect(fill = "lightgreen"),
      # legend.box.background = element_rect(fill = "orange", color = "purple", linewidth = 1),
      plot.title.position = "plot",
      plot.title = marquee::element_marquee(
        size = 22,
        width = unit(width * 2, "cm"),
        margin = margin(b = 10), hjust = 0),
      plot.subtitle = marquee::element_marquee(
        width = unit(width * 2, "cm"),
        size = 16,
        margin = margin(t = 0, b = 15),
        hjust = 0
      ),
      plot.caption.position = "panel",
      plot.caption = marquee::element_marquee(
        width = unit(width * 2, "cm"),
        color = "grey50",
        hjust = 0
      )
    ) +
    coord_sf(
      default_crs = st_crs(4326),
      crs = st_crs(4326),
      expand = T
    )

  # Save plot
  dir.create("results/maps", showWarnings = FALSE, recursive = TRUE)

  rcrea::quicksave(
    output_file,
    p,
    scale = scale,
    increase_plot_margin_around_logo = increase_plot_margin_around_logo,
    height = height,
    width = width
  )

  # ==== Export CSV with per-state rankings (risk_1 ... risk_20) ====
  # Build a table of top risk factor names per state (up to 20)
  max_risks_to_export <- min(20, length(unique(data$rei_name)))

  state_risk_table <- dplyr::bind_rows(lapply(states, function(st) {
    state_data <- data %>%
      filter(location_name == st) %>%
      group_by(rei_name) %>%
      summarise(val = mean(val), .groups = 'drop') %>%
      arrange(desc(val))

    risk_names <- state_data$rei_name

    # Initialize columns risk_1..risk_N with NA_character_
    risk_cols <- setNames(as.list(rep(NA_character_, max_risks_to_export)),
                          paste0("risk_", seq_len(max_risks_to_export)))
    limit <- min(length(risk_names), max_risks_to_export)
    if (limit > 0) {
      for (i in seq_len(limit)) {
        risk_cols[[i]] <- risk_names[i]
      }
    }

    data.frame(state = st, as.data.frame(risk_cols), check.names = FALSE)
  }))

  # Write CSV next to the PNG using the same basename
  csv_file <- sub("\\.png$", ".csv", output_file)
  readr::write_csv(state_risk_table, csv_file)

  cat("\n=== Air Pollution Rank Summary ===\n")
  for (rank in 1:max_rank) {
    count <- sum(state_rankings$rank == rank, na.rm = TRUE)
    cat(sprintf("Rank #%d: %d regions\n", rank, count))
  }
  return(p)
}
