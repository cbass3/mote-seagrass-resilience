#!/usr/bin/env Rscript

#--------------------------------------------------
# This script should be run from the main repository folder. 
#
# Purpose:
# Compare shoot number at repotting vs post-treatment
#
# Inputs:
# data/tidy/repotting_seedling_mortality.csv
# data/tidy/posttreatment_seedling_mortality.csv
#
# Output plots saved in:
# output/shoot_difference_plots/
#--------------------------------------------------

library(tidyverse)

# File Paths
repotting_file <- "data/tidy/repotting_seedling_mortality.csv"
post_file <- "data/tidy/post_treatment_seedling_mortality.csv"

output_dir <- "output/shoot_difference_plots"

# Read in the datasets
repotting <- read_csv(repotting_file, show_col_types = FALSE)
post_treatment <- read_csv(post_file, show_col_types = FALSE)

# Rename the shoot columns in each dataset so they can clearly join
repotting <- repotting %>%
  rename(
    Shoots_Repotting = Num_of_Shoots
  ) %>%
  select(
    Master_ID,
    Shoots_Repotting
  )

post_treatment <- post_treatment %>%
  rename(
    Shoots_Post_Treatment = Shoots_Total
  ) %>%
  select(
    Master_ID,
    Shoots_Post_Treatment
  )

# Join datasets by Master_ID
shoots <- repotting %>%
  inner_join(
    post_treatment,
    by = "Master_ID"
  )

# Extract info from Master_ID
#
# Master_ID format:
# CollectionSite_TreatmentGroup_Raceway#_Pot#_Seedling#
shoots <- shoots %>%
  separate(
    Master_ID,
    into = c(
      "Collection_Site",
      "Treatment_Group",
      "Raceway",
      "Pot",
      "Seedling"
    ),
    sep = "_",
    remove = FALSE,
    extra = "drop",
    fill = "right"
  )

# Calculate shoot difference
shoots <- shoots %>%
  mutate(
    Shoots_Repotting = as.numeric(Shoots_Repotting),
    Shoots_Post_Treatment = as.numeric(Shoots_Post_Treatment),
    Shoot_Difference = Shoots_Post_Treatment - Shoots_Repotting
  )

# Save a CSV of the values used for plotting
write_csv(
  shoots,
  file.path(output_dir, "shoot_difference_values.csv")
)

# Split data by collection site and treatment group
shoot_groups <- shoots %>%
  filter(
    !is.na(Collection_Site),
    !is.na(Treatment_Group),
    !is.na(Shoot_Difference)
  ) %>%
  group_by(Collection_Site, Treatment_Group) %>%
  group_split()

# Make one plot per group
for (plot_data in shoot_groups) {

  # Get collection site and treatment group for this plot
  site <- unique(plot_data$Collection_Site)
  treatment <- unique(plot_data$Treatment_Group)

  # Order seedlings by shoot difference
  plot_data <- plot_data %>%
    arrange(Shoot_Difference) %>%
    mutate(
      Seedling_Order = row_number()
    )

  # Create plot
  p <- ggplot(
    plot_data,
    aes(
      x = Seedling_Order,
      y = Shoot_Difference,
      fill = Shoot_Difference > 0
    )
  ) +
    geom_col() +
    geom_hline(
      yintercept = 0,
      color = "black",
      linewidth = 0.5
    ) +
    scale_fill_manual(
      values = c(
        "TRUE" = "steelblue",
        "FALSE" = "tomato"
      ),
      labels = c(
        "TRUE" = "Gained shoots",
        "FALSE" = "Same or fewer shoots"
      ),
      name = "change"
    ) +
    labs(
      title = paste(site, "-", treatment),
      subtitle = "Shoot difference from repotting to post-treatment",
      x = "Seedlings ordered by shoot difference",
      y = "Shoot difference\n(Post-treatment - Repotting)"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(face = "bold")
    )

 # Create file name
  safe_site <- site %>%
    str_replace_all("[^A-Za-z0-9]", "_")

  safe_treatment <- treatment %>%
    str_replace_all("&", "and") %>%
    str_replace_all("[^A-Za-z0-9]", "_")

  output_file <- file.path(
    output_dir,
    paste0(
      safe_site,
      "_",
      safe_treatment,
      "_shoot_difference.png"
    )
  )

  # Save plot 
  ggsave(
    filename = output_file,
    plot = p,
    width = 8,
    height = 5,
    dpi = 300
  )

  message("Saved plot: ", output_file)
}

message("Done. Plots saved in: ", output_dir)
