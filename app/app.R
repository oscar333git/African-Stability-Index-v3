# The comparison view (PLAN.md, phases 2 and 3): compare any selection of states on any indicator, on a map, as a
# table, over time, or against a second indicator. States are chosen from a searchable list, a whole regional
# community at once, or by clicking them on the map or in the relation view (as in v2's Data view). Reads only
# data/clean/, written by the scripts.
#
# Run from RStudio with "Run App", or: shiny::runApp("app")

library(shiny)
library(bslib)   # page layout and theme
library(ggplot2) # the graphs
library(mapgl)   # the map (MapLibre, the map engine v2 used)
library(sf)      # the map's shapes

clean_dir <- file.path("..", "data", "clean") # runApp() works inside app/, so the data are one folder up

countries   <- readRDS(file.path(clean_dir, "countries.rds"))
indicators  <- readRDS(file.path(clean_dir, "indicators.rds"))
panel       <- readRDS(file.path(clean_dir, "indicator_panel.rds"))
map_states  <- readRDS(file.path(clean_dir, "map_states.rds"))  # written by Scripts/map_geometry.R
map_islands <- readRDS(file.path(clean_dir, "map_islands.rds"))
map_world   <- readRDS(file.path(clean_dir, "map_world.rds"))

construct_names <- c(GOV = "Governance and State Capacity", VOI = "Political Voice and Representation",
                     SEC = "Security and Violence", MAC = "Macroeconomic and Fiscal Stability",
                     EXT = "External Exposure and Economic Structure", HUM = "Human Development and Demography",
                     COH = "Social Cohesion and Equity", ENV = "Environment and Climate Exposure")

# the indicator picker, grouped by planned construct
indicator_choices <- lapply(split(indicators, factor(indicators$construct, levels = names(construct_names))),
                            function(d) setNames(d$indicator, d$label))
names(indicator_choices) <- construct_names[names(indicator_choices)]

# the states, and the AU's eight Regional Economic Communities as ready-made selections
state_choices <- setNames(countries$iso3, countries$name)
rec_columns   <- grep("^rec_", names(countries), value = TRUE)
rec_labels    <- c(rec_uma = "UMA", rec_cen_sad = "CEN-SAD", rec_comesa = "COMESA", rec_eac = "EAC",
                   rec_eccas = "ECCAS", rec_ecowas = "ECOWAS", rec_igad = "IGAD", rec_sadc = "SADC")

# the default year: the latest in which at least 80% of state-indicator cells were measured that year
measured_share <- tapply(panel$provenance == "observed", panel$year, mean)
default_year   <- max(as.integer(names(measured_share)[measured_share >= 0.80]))

# Colours: the dataviz skill's validated categorical palette for a white surface, in its fixed order (checked with
# its validate_palette.js on 2026-12-12: worst adjacent colour-blind separation ΔE 11.8, normal-vision 20.5). Four
# slots are below 3:1 contrast on white, so the Table tab, a legend and direct labels carry identity too.
palette        <- c("#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac", "#008a17", "#6a4ce2", "#ec4647")
highlight_max  <- length(palette) # up to 8 states get a colour each; beyond that they are grey, with the mean
label_max      <- 4               # up to 4 lines are also named at their ends
highlight      <- "#257de0"       # the one highlight colour in the relation view (selected states)
text_ink       <- "#191919"
muted_ink      <- "#666666"

# The map: v1's light, flat look by default (pale sea, white land, the 54 states coloured, grey for no value), with a
# switch to v2's satellite imagery. The fill is the dataviz skill's sequential blue in five steps (its steps 100, 250,
# 400, 550 and 700): darker is higher. Chosen states are outlined in the text ink.
ramp       <- c("#cce3fd", "#84b9f3", "#338ced", "#1b64be", "#0e3d7e")
no_value   <- "#d4d4d4"
sea        <- "#eaf2f8"
land       <- "#ffffff"
outline    <- "#c3ccd5"
eox_tiles  <- paste0("https://tiles.maps.eox.at/wmts/1.0.0/s2cloudless-2025_3857/default/GoogleMapsCompatible/",
                     "{z}/{y}/{x}.jpg")
eox_credit <- paste0('<a href="https://cloudless.eox.at" target="_blank">EOxCloudless</a> by EOX IT Services GmbH ',
                     "(contains modified Copernicus Sentinel data 2025), CC BY-NC-SA 4.0")
africa_box <- c(-26, -36, 60, 38) # west, south, east, north: every state, Cabo Verde to Mauritius

# the map's base: the sea, and v2's satellite imagery (hidden until the switch is used)
base_style <- list(
  version = 8,
  sources = list(satellite = list(type = "raster", tiles = list(eox_tiles), tileSize = 256, maxzoom = 15,
                                  attribution = eox_credit)),
  layers = list(
    list(id = "sea", type = "background", paint = list(`background-color` = sea)),
    list(id = "satellite", type = "raster", source = "satellite", layout = list(visibility = "none"))
  )
)

# a number as people read it: 4 significant digits, thousands separated
fmt <- function(x) vapply(x, function(v) if (is.na(v)) "—" else
  format(signif(v, 4), big.mark = ",", scientific = FALSE), character(1))

# fifths for the map's colours: of the 0–100 score (fixed, so years and indicators compare), or, for published
# values, of the states with a value that year (each colour holds about a fifth of them)
map_classes <- function(v, pomp) {
  cls <- rep(NA_integer_, length(v))
  ok  <- !is.na(v)
  if (pomp) cls[ok] <- pmin(5L, as.integer(floor(v[ok] / 20)) + 1L)
  else if (any(ok)) cls[ok] <- pmax(1L, as.integer(ceiling(5 * rank(v[ok], ties.method = "min") / sum(ok))))
  cls
}

# a legend swatch
swatch <- function(colour, label) span(class = "d-inline-flex align-items-center me-3",
  span(style = sprintf("display:inline-block;width:14px;height:14px;margin-right:5px;background:%s;
                        border:1px solid %s;", colour, outline)), label)



# ----- Layout -----

map_card <- card(
  card_header(class = "d-flex justify-content-between align-items-center",
              span("Map"),
              div(class = "map-switch",
                  radioButtons("basemap", NULL, inline = TRUE,
                               choices = c("Flat" = "flat", "Satellite" = "satellite")))),
  card_body(padding = 0, maplibreOutput("map", height = "540px")),
  card_footer(uiOutput("map_legend"))
)

ui <- page_sidebar(
  title = div(
    span("African Stability Index v3", style = "font-weight: 700;"),
    span("54 African Union member states · 73 indicators · 2000–2025",
         style = "font-size: 0.8rem; opacity: 0.75; margin-left: 12px;")
  ),
  theme = bs_theme(version = 5, primary = "#1d3a6b", bg = "#ffffff", fg = "#222222",
                   base_font = font_collection("Segoe UI", "system-ui", "sans-serif")),
  fillable = FALSE, # the page scrolls; the map and the graphs keep their heights

  sidebar = sidebar(
    width = 320,
    selectInput("indicator", "Indicator", choices = indicator_choices, selected = "ge_estimate"),
    radioButtons("scale", NULL, inline = TRUE,
                 choices = c("Published value" = "raw_value", "0–100 score (POMP)" = "pomp_score")),
    selectizeInput("states", "States", choices = state_choices, multiple = TRUE,
                   selected = c("KEN", "TZA", "UGA"),
                   options = list(placeholder = "Search for a state…", plugins = list("remove_button"))),
    div(class = "small text-muted mb-2", textOutput("selection_n", inline = TRUE),
        " Or click states on the map."),
    div(class = "small text-muted mb-1", "Add a whole regional community:"),
    div(lapply(rec_columns, function(col)
      actionButton(paste0("add_", col), rec_labels[[col]], class = "btn-sm btn-outline-secondary mb-1"))),
    div(class = "mt-2",
        actionButton("all_states", "All 54", class = "btn-sm btn-outline-secondary"),
        actionButton("clear_states", "Clear", class = "btn-sm btn-outline-secondary")),
    hr(),
    sliderInput("year", "Year (map, table and relation)", min = min(panel$year), max = max(panel$year),
                value = default_year, step = 1, sep = ""),
    checkboxInput("weighted", "Weight group summaries by population", value = FALSE),
    div(class = "small text-muted",
        "Each state counts once unless weighted. Hollow points were carried forward from an earlier year ",
        "(at most 5); gaps are missing data, never filled.")
  ),

  tags$style(".map-switch .form-group { margin-bottom: 0; } .map-switch .shiny-options-group { margin: 0; }"),
  layout_columns(
    col_widths = breakpoints(sm = 12, xl = c(5, 7)), # side by side on wide screens; stacked below 1200 px
    map_card,
    navset_card_tab(
      nav_panel("Table", uiOutput("table_note"), tableOutput("table")),
      nav_panel("Over time",
                plotOutput("lines", height = "520px", hover = hoverOpts("lines_hover", delay = 80)),
                uiOutput("lines_hover_text"), uiOutput("lines_note")),
      nav_panel("Relation",
                selectInput("indicator_y", "Against", choices = indicator_choices, selected = "gdp_pc_ppp"),
                plotOutput("relation", height = "480px", hover = hoverOpts("relation_hover", delay = 80),
                           click = "relation_click"),
                uiOutput("relation_hover_text"), uiOutput("relation_note"))
    )
  )
)



# ----- Server -----

server <- function(input, output, session) {

  # the selection: add a community's members, all states, or clear
  for (col in rec_columns) local({
    column <- col
    observeEvent(input[[paste0("add_", column)]], {
      members <- countries$iso3[countries[[column]] == 1]
      updateSelectizeInput(session, "states", selected = union(input$states, members))
    })
  })
  observeEvent(input$all_states, updateSelectizeInput(session, "states", selected = countries$iso3))
  observeEvent(input$clear_states, updateSelectizeInput(session, "states", selected = character(0)))

  # a click on a state (on the map or in the relation view) adds it, or takes it out if it is already chosen
  toggle_state <- function(iso3) {
    if (is.null(iso3) || !(iso3 %in% countries$iso3)) return(invisible()) # the sea, or a state outside the 54
    now <- as.character(input$states)
    updateSelectizeInput(session, "states", selected = if (iso3 %in% now) setdiff(now, iso3) else c(now, iso3))
  }

  selected <- reactive(as.character(input$states))
  label_of <- function(ind) indicators$label[indicators$indicator == ind]
  output$selection_n <- renderText(paste0(length(selected()), " of 54 chosen."))

  # each state keeps its colour while others are added or removed: a newly chosen state takes the first free slot,
  # and a removed state frees its slot (the colour follows the state, never its position in the list)
  slots <- reactiveVal(rep(NA_character_, length(palette)))
  observeEvent(input$states, ignoreNULL = FALSE, {
    s <- slots()
    s[!(s %in% input$states)] <- NA
    for (iso3 in setdiff(input$states, s)) if (anyNA(s)) s[which(is.na(s))[1]] <- iso3
    slots(s)
  })
  colour_of <- reactive({
    s <- slots()
    taken <- !is.na(s)
    setNames(palette[taken], countries$name[match(s[taken], countries$iso3)])
  })
  scale_label <- reactive(if (input$scale == "pomp_score") "0–100 score (POMP; higher = more stable)" else
    "published value")

  # one indicator for the selected states, every year
  chosen <- reactive({
    d <- panel[panel$indicator == input$indicator & panel$iso3 %in% selected(), ]
    d$value <- d[[input$scale]]
    d$name  <- countries$name[match(d$iso3, countries$iso3)]
    d
  })

  # a group summary: unweighted (each state once), or weighted by population in the same year
  summarise_group <- function(values, iso3, year) {
    ok <- !is.na(values)
    if (!any(ok)) return(c(mean = NA, median = NA, n = 0))
    if (isTRUE(input$weighted)) {
      pop <- panel$raw_value[panel$indicator == "population_total" & panel$year == year][
        match(iso3, panel$iso3[panel$indicator == "population_total" & panel$year == year])]
      ok <- ok & !is.na(pop)
      return(c(mean = weighted.mean(values[ok], pop[ok]), median = NA, n = sum(ok)))
    }
    c(mean = mean(values[ok]), median = median(values[ok]), n = sum(ok))
  }


  # ----- Map -----

  # every state's value for the indicator in the year, and its colour class
  map_values <- reactive({
    d <- panel[panel$indicator == input$indicator & panel$year == input$year, ]
    d$value <- d[[input$scale]]
    d$class <- map_classes(d$value, input$scale == "pomp_score")
    d
  })

  # the shapes with what the map shows on them: fill colour, whether chosen, and the hover text
  dress <- function(shapes, d, chosen_states) {
    i <- match(shapes$iso3, d$iso3)
    shapes$fill   <- ifelse(is.na(d$class[i]), no_value, ramp[d$class[i]])
    shapes$chosen <- shapes$iso3 %in% chosen_states
    how <- ifelse(is.na(d$value[i]), "no value",
                  paste0(fmt(d$value[i]), ifelse(d$provenance[i] == "observed",
                                                 paste0(", measured in ", d$source_year[i]),
                                                 paste0(", carried forward from ", d$source_year[i]))))
    shapes$tip <- paste0("<strong>", shapes$name, "</strong><br>", how, "<br><span style='color:", muted_ink,
                         "'>Click to ", ifelse(shapes$chosen, "remove", "add"), "</span>")
    shapes
  }

  output$map <- renderMaplibre({
    d <- isolate(map_values()) # drawn once; later changes are sent to the drawn map below
    now <- isolate(selected())
    maplibre(style = base_style, projection = "mercator", bounds = africa_box,
             fitBoundsOptions = list(padding = 24), attributionControl = list(compact = TRUE)) |>
      add_source(id = "world", data = map_world, attribution = "Borders: Natural Earth (public domain)") |>
      add_fill_layer(id = "world-fill", source = "world", fill_color = land) |>
      add_line_layer(id = "world-lines", source = "world", line_color = outline, line_width = 0.6) |>
      add_source(id = "states", data = dress(map_states, d, now)) |>
      add_fill_layer(id = "states-fill", source = "states", fill_color = get_column("fill"), tooltip = "tip") |>
      add_line_layer(id = "states-lines", source = "states", line_color = "#ffffff", line_width = 0.8) |>
      add_line_layer(id = "states-chosen", source = "states", line_color = text_ink, line_width = 2.2,
                     filter = list("==", list("get", "chosen"), TRUE)) |>
      add_source(id = "islands", data = dress(map_islands, d, now)) |>
      add_circle_layer(id = "islands", source = "islands", circle_color = get_column("fill"), circle_radius = 6,
                       circle_stroke_color = list("case", list("get", "chosen"), text_ink, "#ffffff"),
                       circle_stroke_width = list("case", list("get", "chosen"), 2.2, 1), tooltip = "tip") |>
      add_navigation_control(show_compass = FALSE) |>
      htmlwidgets::onRender("function(el) {
        const map = this.getMap();
        // a click closes the hover text, so the next hover shows whether the state is now chosen
        map.on('click', () => { if (window._activeTooltip) window._activeTooltip.remove(); });
        // the switch's projection (flat or globe), set as soon as the style is ready
        Shiny.addCustomMessageHandler('map_projection', (p) => map.setProjection({ type: p }));
      }")
  })

  # new values or a new selection recolour the drawn map, without redrawing it
  observe({
    d <- map_values()
    now <- selected()
    maplibre_proxy("map") |>
      set_source(layer_id = "states-fill", source = dress(map_states, d, now)) |>
      set_source(layer_id = "islands", source = dress(map_islands, d, now))
  })

  # the switch: v1's flat map, or v2's satellite imagery on a globe with the states' colours over it (chosen states
  # are outlined in white there, since the text ink is lost on dark imagery)
  observeEvent(input$basemap, ignoreInit = TRUE, {
    sat <- input$basemap == "satellite"
    mark <- if (sat) "#ffffff" else text_ink
    maplibre_proxy("map") |>
      set_layout_property("satellite", "visibility", if (sat) "visible" else "none") |>
      set_layout_property("world-fill", "visibility", if (sat) "none" else "visible") |>
      set_paint_property("world-lines", "line-color", if (sat) "rgba(255,255,255,0.45)" else outline) |>
      set_paint_property("states-lines", "line-color", if (sat) "rgba(255,255,255,0.5)" else "#ffffff") |>
      set_paint_property("states-fill", "fill-opacity", if (sat) 0.6 else 1) |>
      set_paint_property("states-chosen", "line-color", mark) |>
      set_paint_property("islands", "circle-stroke-color",
                         list("case", list("get", "chosen"), mark, if (sat) text_ink else "#ffffff"))
    session$sendCustomMessage("map_projection", if (sat) "globe" else "mercator")
  })

  observeEvent(input$map_feature_click, toggle_state(input$map_feature_click$properties$iso3))

  output$map_legend <- renderUI({
    d <- map_values()
    pomp <- input$scale == "pomp_score"
    if (all(is.na(d$value))) return(div(class = "small text-muted",
      "No state has a value for this indicator in ", input$year,
      if (pomp) " on the 0–100 score (it is not scored)." else "."))
    present <- sort(unique(d$class[!is.na(d$class)]))
    keys <- lapply(present, function(k) swatch(ramp[k], if (pomp) paste0((k - 1) * 20, "–", k * 20) else
      paste0(fmt(min(d$value[d$class %in% k])), " to ", fmt(max(d$value[d$class %in% k])))))
    keys <- c(keys, list(swatch(no_value, paste0("no value (", sum(is.na(d$value)), ")"))))
    reverse <- indicators$keying[indicators$indicator == input$indicator] == "reverse"
    note <- if (pomp) "Fixed fifths of the 0–100 score; darker is more stable." else
      paste0("Fifths of the ", sum(!is.na(d$value)), " states with a value; darker is higher",
             if (reverse) " (for this indicator, higher is less stable)." else ".")
    tagList(div(class = "small", strong(label_of(input$indicator)), " · ", input$year),
            div(class = "small d-flex flex-wrap mt-1", keys),
            div(class = "small text-muted mt-1", note, " Hover a state for its value; click it to add or remove it.",
                " The five smallest island states are drawn as dots."))
  })


  # ----- Table -----

  output$table <- renderTable({
    d <- chosen()
    d <- d[d$year == input$year, ]
    validate(need(nrow(d) > 0, "Choose at least one state."))
    out <- data.frame(
      State = d$name,
      Value = d$value,
      `Measured in` = ifelse(is.na(d$source_year), "—", d$source_year),
      How = ifelse(d$provenance == "observed", "measured", ifelse(d$provenance == "carried_forward",
                                                                  "carried forward", "missing")),
      check.names = FALSE)
    out <- out[order(-out$Value, na.last = TRUE), ]
    s <- summarise_group(d$value, d$iso3, input$year)
    rbind(out, data.frame(State = if (isTRUE(input$weighted)) "Selection, population-weighted mean" else
                            "Selection, mean (median)",
                          Value = s[["mean"]],
                          `Measured in` = paste0(s[["n"]], " of ", nrow(d), " states with a value"),
                          How = if (is.na(s[["median"]])) "" else paste0("median ", signif(s[["median"]], 4)),
                          check.names = FALSE))
  }, digits = 3, na = "—")

  output$table_note <- renderUI(div(class = "small text-muted mb-2",
    strong(label_of(input$indicator)), " · ", input$year, " · ", scale_label()))


  # ----- Over time -----

  output$lines <- renderPlot({
    d <- chosen()
    validate(need(nrow(d) > 0, "Choose at least one state."))
    d$carried <- d$provenance == "carried_forward"
    many <- length(unique(d$iso3)) > highlight_max
    g <- ggplot(d, aes(x = year, y = value, group = iso3))
    if (many) {
      means <- do.call(rbind, lapply(split(d, d$year), function(y)
        data.frame(year = y$year[1], value = summarise_group(y$value, y$iso3, y$year[1])[["mean"]])))
      g <- g + geom_line(colour = "#cfcfcf", linewidth = 0.5, na.rm = TRUE) +
        geom_line(data = means, aes(x = year, y = value), inherit.aes = FALSE, colour = "#1d3a6b",
                  linewidth = 1.1, na.rm = TRUE)
    } else {
      g <- g + geom_line(aes(colour = name), linewidth = 0.7, na.rm = TRUE) +
        geom_point(aes(colour = name, shape = carried), size = 2.6, stroke = 1, na.rm = TRUE) +
        scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 21), guide = "none") +
        scale_colour_manual(values = colour_of(), name = NULL)
      if (length(unique(d$iso3)) <= label_max) {
        # name each line at its last value, in the text ink (the colour beside it carries identity)
        ends <- do.call(rbind, lapply(split(d[!is.na(d$value), ], d$iso3[!is.na(d$value)]),
                                      function(s) s[which.max(s$year), ]))
        g <- g + geom_text(data = ends, aes(label = name), colour = text_ink, hjust = -0.15, size = 3.6) +
          scale_x_continuous(expand = expansion(mult = c(0.02, 0.16)))
      }
    }
    g + labs(x = NULL, y = scale_label(), title = label_of(input$indicator)) +
      theme_minimal(base_size = 13) +
      theme(legend.position = "bottom", panel.grid.minor = element_blank(),
            panel.grid.major = element_line(colour = "#ececec"), axis.text = element_text(colour = muted_ink),
            plot.title = element_text(colour = text_ink, size = 13))
  })

  # hover: the nearest point's state, year, value and how it was measured
  output$lines_hover_text <- renderUI({
    h <- input$lines_hover
    if (is.null(h)) return(div(class = "small text-muted", "Hover over a point for its value."))
    near <- nearPoints(chosen(), h, xvar = "year", yvar = "value", maxpoints = 1, threshold = 12)
    if (nrow(near) == 0) return(div(class = "small text-muted", "Hover over a point for its value."))
    how <- if (near$provenance == "observed") "measured that year" else paste0("carried forward from ", near$source_year)
    div(class = "small", strong(near$name), ", ", near$year, ": ", signif(near$value, 4), " (", how, ")")
  })

  output$lines_note <- renderUI({
    n <- length(selected())
    div(class = "small text-muted", if (n > highlight_max)
      paste0(n, " states: each in grey, with the selection's ",
             if (isTRUE(input$weighted)) "population-weighted" else "unweighted", " mean in blue.") else
      "Hollow points: carried forward from an earlier year.")
  })


  # ----- Relation -----

  relation_data <- reactive({
    get_values <- function(ind) {
      d <- panel[panel$indicator == ind & panel$year == input$year, c("iso3", input$scale)]
      setNames(d, c("iso3", ind))
    }
    d <- merge(get_values(input$indicator), get_values(input$indicator_y), by = "iso3")
    names(d)[2:3] <- c("x", "y")
    d$chosen <- d$iso3 %in% selected()
    d
  })

  output$relation <- renderPlot({
    d <- relation_data()
    both <- d[!is.na(d$x) & !is.na(d$y), ]
    validate(need(nrow(both) >= 3, "Fewer than 3 states have both values in this year."))
    ggplot(both, aes(x = x, y = y)) +
      geom_point(colour = "#bdbdbd", size = 2.6) +
      geom_point(data = both[both$chosen, ], fill = highlight, colour = "white", shape = 21, size = 3.4,
                 stroke = 0.8) +
      geom_text(data = both[both$chosen, ], aes(label = iso3), colour = text_ink, vjust = -1, size = 3.4) +
      labs(x = label_of(input$indicator), y = label_of(input$indicator_y),
           title = paste0(input$year, " · ", scale_label())) +
      theme_minimal(base_size = 13) +
      theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#ececec"),
            axis.text = element_text(colour = muted_ink), plot.title = element_text(colour = text_ink, size = 13))
  })

  # the point under the pointer (hover names it, a click adds or removes its state)
  relation_point <- function(at) {
    d <- relation_data()
    d <- d[!is.na(d$x) & !is.na(d$y), ]
    if (is.null(at)) d[0, ] else nearPoints(d, at, xvar = "x", yvar = "y", maxpoints = 1, threshold = 12)
  }

  output$relation_hover_text <- renderUI({
    near <- relation_point(input$relation_hover)
    if (nrow(near) == 0) return(div(class = "small text-muted",
                                    "Hover over a point for its state; click it to add or remove the state."))
    div(class = "small", strong(countries$name[countries$iso3 == near$iso3]), ": ", signif(near$x, 4), " and ",
        signif(near$y, 4), span(class = "text-muted", if (near$chosen) " · click to remove" else " · click to add"))
  })

  observeEvent(input$relation_click, {
    near <- relation_point(input$relation_click)
    if (nrow(near) == 1) toggle_state(near$iso3)
  })

  output$relation_note <- renderUI({
    d <- relation_data()
    both <- d[!is.na(d$x) & !is.na(d$y), ]
    if (nrow(both) < 3) return(NULL)
    r <- cor(both$x, both$y)
    div(class = "small text-muted",
        sprintf("Pearson r = %.2f across the %d states with both values (all states, not only the selection). ",
                r, nrow(both)),
        "Blue: the selected states. A correlation between states says nothing about causes.")
  })
}

shinyApp(ui, server)
