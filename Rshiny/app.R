library(shiny)
library(leaflet)
d <- read.csv('C:/Users/liqiq/capstone/finalproject/CitiBike_Combined/trips.csv', colClasses=c(start_station_id="character"))
trip_ui <- fluidPage(titlePanel("Explore NYC Citi Bike e-bike use"),
                     sidebarLayout(sidebarPanel(selectInput("month","Trip month",c("Both",unique(d$month))),
                                                checkboxGroupInput("rider","Rider type",c("member","casual"),selected=c("member","casual")),
                                                sliderInput("hour","Starting hours",0,23,c(0,23)),numericInput("sample_minimum","Minimum sampled starts per mapped station",30,min=1)),
                                   mainPanel(textOutput("summary"), tabsetPanel( tabPanel("Starting hour", plotOutput("hourly")),
                                                                                 tabPanel("Starting stations", leaflet::leafletOutput("stations", height = "520px")),
                                                                                 tabPanel("Group totals", tableOutput("groups"))
                                   ),
                                             p("NYC trips lasting 1–120 minutes, September and October 2026. Percentages describe observed trips."))))
trip_server <- function(input,output,session){
  trips <- reactive({x <- subset(d,(input$month=="Both" | month==input$month) & member_casual %in% input$rider & start_hour>=input$hour[1] & start_hour<=input$hour[2]);validate(need(nrow(x)>0,"Select a rider type with trips."));x})
  output$summary <- renderText(sprintf("%s selected trips · %.1f%% electric",format(nrow(trips()),big.mark=","),100*mean(trips()$ebike)))
  output$groups <- renderTable({x<-trips();data.frame(Rider=names(table(x$member_casual)),Trips=as.vector(table(x$member_casual)),ElectricPercent=round(100*as.vector(tapply(x$ebike,x$member_casual,mean)),2))})
  output$hourly <- renderPlot({x<-trips(); cols<-c(member="#236080",casual="#b44726"); plot(0,type="n",xlim=c(0,23),ylim=c(0,100),xlab="Start hour",ylab="Electric trips (%)"); for(k in unique(x$member_casual)){v<-subset(x,member_casual==k);h<-aggregate(ebike~start_hour,v,mean);lines(h$start_hour,100*h$ebike,type="b",col=cols[k])};legend("bottomleft",legend=input$rider,col=cols[input$rider],lty=1)})
  output$stations <- renderLeaflet({
    x <- trips()
    req(is.finite(input$sample_minimum))
    totals <- aggregate(cbind(electric = ebike, starts = rep(1L, nrow(x))) ~ start_station_id,
                        data = x, FUN = sum)
    totals <- totals[totals$starts >= input$sample_minimum, , drop = FALSE]
    validate(need(nrow(totals) > 0, "Lower the minimum sampled starts or widen the trip filters."))
    idx <- match(totals$start_station_id, stations$start_station_id)
    share <- totals$electric / totals$starts
    names <- stations$name[idx]
    names[is.na(names)] <- totals$start_station_id[is.na(names)]
    map <- leaflet(options = leafletOptions(preferCanvas = TRUE)) |> addTiles() |>
      setView(-73.95, 40.76, 11)
    map |> addCircleMarkers(
      lng = stations$lng[idx], lat = stations$lat[idx], radius = 5,
      color = "#263c40", weight = 1, fillColor = palette(share), fillOpacity = 0.9,
      label = paste(names, pct(share)),
      popup = sprintf("<b>%s</b><br>%s of %s selected starts used an e-bike<br><b>%s electric</b>",
                      htmltools::htmlEscape(names), totals$electric, totals$starts, pct(share))
    ) |> addLegend("bottomright", pal = palette, values = c(0, 1),
                   title = "Sampled e-bike share",
                   labFormat = labelFormat(transform = function(x) 100*x, suffix = "%"))
  })
  
}

library(shiny)
library(leaflet)
stations <- read.csv('C:/Users/liqiq/capstone/finalproject/CitiBike_Combined/stations.csv', colClasses=c(start_station_id="character"))
palette <- colorNumeric("viridis", domain=c(0,1))
pct <- function(x) sprintf("%.1f%%", 100*x)
detail <- function(d) sprintf("<b>%s</b><br>%s e-bike starts / %s total<br><b>%s electric</b><br>95%% Wilson interval: %s to %s",
                              htmltools::htmlEscape(d$name),format(d$ebikes,big.mark=",",trim=TRUE),format(d$n,big.mark=",",trim=TRUE),pct(d$share),pct(d$ci_low),pct(d$ci_high))
station_ui <- fluidPage(
  tags$head(tags$style(HTML("body{background:#f6f8f7;color:#153a41;font-family:'Source Sans 3',sans-serif}.well{background:white}h2,h3{font-weight:650}.leaflet-container{background:#e8f0f2}"))),
  titlePanel("Where do Citi Bike trips most often start on an e-bike?"),
  p("New York City · September–October 2026 · Trips lasting 1–120 minutes"),
  sidebarLayout(sidebarPanel(
    numericInput("minimum","Minimum trip starts per station",200,min=1,step=1),
    sliderInput("range","E-bike share (%)",0,100,c(0,100)),
    selectizeInput("station","Find a station in this selection",choices=NULL),
    p("Click a station for counts and its 95% interval. Raise the minimum to compare busier stations.")),
    mainPanel(textOutput("count"),leafletOutput("map",height="520px"),h3("Highest e-bike shares"),tableOutput("leaders"))))
station_server <- function(input,output,session){
  eligible <- reactive({
    req(is.finite(input$minimum),length(input$range)==2)
    x <- subset(stations,n>=input$minimum & 100*share>=input$range[1] & 100*share<=input$range[2])
    x[order(-x$share,-x$n,x$name),]
  })
  output$map <- renderLeaflet({
    leaflet(options=leafletOptions(preferCanvas=TRUE)) |> addTiles() |>
      setView(-73.95,40.76,11) |>
      addLegend("bottomright",pal=palette,values=c(0,1),title="E-bike share",labFormat=labelFormat(transform=function(x)100*x,suffix="%"))
  })
  observe({
    x <- eligible()
    updateSelectizeInput(session,"station",choices=c("Choose a station"="",setNames(x$start_station_id,x$name)),selected="",server=TRUE)
    m <- leafletProxy("map") |> clearMarkers() |> clearPopups()
    if(nrow(x)) addCircleMarkers(m,data=x,lng=~lng,lat=~lat,radius=5,weight=1,color="#344747",fillColor=~palette(share),fillOpacity=.9,label=~paste(name,pct(share)),popup=detail(x))
  })
  observeEvent(input$station,{
    x <- eligible(); d <- x[x$start_station_id==input$station,,drop=FALSE];req(nrow(d)==1)
    leafletProxy("map") |> setView(d$lng,d$lat,15) |> clearPopups() |> addPopups(d$lng,d$lat,detail(d))
  },ignoreInit=TRUE)
  output$count <- renderText(sprintf("%s stations match these filters.",format(nrow(eligible()),big.mark=",")))
  output$leaders <- renderTable({
    d <- head(eligible(),10); validate(need(nrow(d)>0,"No stations match. Lower the trip minimum or widen the share range."))
    data.frame(Station=d$name,"E-bike starts"=d$ebikes,"Total starts"=d$n,"E-bike share"=pct(d$share),check.names=FALSE)
  },digits=0)
}

ui <- navbarPage("NYC Citi Bike", tabPanel("Trip explorer", trip_ui),
                 tabPanel("Station map and rankings", station_ui))
server <- function(input, output, session) {
  trip_server(input, output, session)
  station_server(input, output, session)
}
shinyApp(ui, server)
