# Load important libraries
library(RcppCNPy)
library(spatstat)
library(readxl)
library(pracma)
library(geometry)
library(ggplot2)
library(alphahull)
library(igraph)
library(sp)

###### Function that computes convex hull window given centroid layer matrix (not used) #########
generate_convexhull_owin <- function(cl) {
  convexhull <- chull(cl)
  # plot the data points
  plot(cl, pch = 19, col = "darkseagreen")
  hull_pts <- c(convexhull, convexhull[1])
  # plot the convex hull
  lines(cl[hull_pts, ], col = "magenta")
  
  convexhull_cc <- rev(convexhull)
  hull_mod_convex <- cl[convexhull_cc,]
  x_convex <- unlist(hull_mod_convex[,1])
  y_convex <- unlist(hull_mod_convex[,2])
  
  W_convex <- owin(poly=list(x=x_convex, y=y_convex)) #create poly window using x,y
  return(W_convex)
}

###### Functions that computes alpha hull window given centroid layer matrix - Run all 3 #######

# function to convert an arc into line segments
# given the center of the arc, the radius, the vector, and the angle (radians)
arc2line <- function(center, r, vector, theta, npoints = 100) {
  # Get the angles at the extremes of the arcs
  angles <- anglesArc(vector, theta)
  # Generate sequence of angles along the arc to determine the points
  seqang <- seq(angles[1], angles[2], length = npoints)
  # Generate x coordinates for points along the arc
  x <- center[1] + r * cos(seqang)
  # Generate y coordinates for points along the arc
  y <- center[2] + r * sin(seqang)
  coords.xy <- cbind(x,y)
  line <- Line(coords = coords.xy)
  return(line)
}

# converting the alpha hull generated to lines
ahull2lines <- function(hull){
  arclist <- hull$arcs
  lines <- list()
  for (i in 1:nrow(arclist)) {
    # Extract the attributes of arc i
    center_i <- arclist[i, 1:2]
    radius_i <- arclist[i, 3]
    vector_i <- arclist[i, 4:5]
    theta_i <- arclist[i, 6]
    # Convert arc i into a Line object
    line_i <- arc2line(center = center_i, r = radius_i, vector = vector_i, theta = theta_i)
    list_length <- length(lines)
    if(list_length > 0){
      # If a line has already been added to the list of lines
      # Define last_line_coords as the coordinates of the last line added to the list before the ith line
      last_line_coords <- lines[[list_length]]@coords
    }
    if(i == 1){
      # Add the first line to the list of lines
      lines[[i]] <- line_i
    } else if(isTRUE(all.equal(line_i@coords[1,], last_line_coords[nrow(last_line_coords),]))){
      # If the first coordinate in the ith line is equal to the last coordinate in the previous line
      # then those lines should be connected
      # Row bind the coordinates for the ith line to the coordinates of the previous line in the list
      lines[[list_length]]@coords <- rbind(last_line_coords, line_i@coords[2:nrow(line_i@coords),])
    } else {
      # If the first coordinate in the ith line does not match the last coordinate in the previous line
      # then the ith line represents a new line
      # Add the ith line to the list as a new element
      lines[[length(lines) + 1]] <- line_i
    }
  }
  # Convert the list of lines to a Line object
  lines <- Lines(lines, ID = 'l')
  # Convert the Line object to a SpatialLines object
  sp_lines <- SpatialLines(list(lines))
  return(sp_lines)
}

#creating the window object: a controls how tight the hull is wrapped around points
generate_alphahull_owin <- function(cl, a=10000) {
  alphahull <- ahull(cl, alpha = a)
  plot(cl, pch = 19, col = "darkseagreen")
  
  lines_1 <- ahull2lines(alphahull)
  
  xhullcoords <- vector()
  yhullcoords <- vector()
  mylines <- lines_1@lines[[1]]@Lines
  for (l in 1:length(mylines)) {
    linexcoords <- mylines[[l]]@coords[,1]
    lineycoords <- mylines[[l]]@coords[,2]
    lines(linexcoords, lineycoords)
    xhullcoords <- c(xhullcoords, linexcoords)
    yhullcoords <- c(yhullcoords, lineycoords)
  }
  xhullcoords_1 <- c(xhullcoords, xhullcoords[1])
  yhullcoords_1 <- c(yhullcoords, yhullcoords[1])
  lines(x=xhullcoords_1, y=yhullcoords_1, col = "magenta")
  
  xhullcoords_cc <- rev(xhullcoords)
  yhullcoords_cc <- rev(yhullcoords)
  
  xhullcoords_cc <- unlist(xhullcoords_cc)
  yhullcoords_cc <- unlist(yhullcoords_cc)
  
  W_convex <- owin(poly=list(x=xhullcoords_cc, y=yhullcoords_cc)) #create poly window using x,y
  return(W_convex)
}

###### Read in data ########

#list the centroid layer data folder path for convenience (or use working directory)
folder_Kfunc_path <-"C:\\Users\\ee11b\\Layer_Clustering\\validation_methods\\debug\\data_Kfunc\\"

#access list of all files in that folder
flist_kfunc <- list.files(path = folder_Kfunc_path)
print(flist_kfunc)

#Read in data from npy array into R matrix
cent_layer_23 <-  npyLoad(paste(folder_Kfunc_path,"23_centroids_layer.npy", sep = ''), "integer")


###### Generate the PPP Object from centroid layer #########

# Create the 1 ppp object from points in numpy form with ALPHA 
cent_layer_23
xcent <- unlist(cent_layer_23[,1])
ycent <- unlist(cent_layer_23[,2])
W_alpha <- generate_alphahull_owin(cent_layer_23, 17000) #generate alpha window

#generate the ppp_obj: can now be used with spatial statistics!!!
ppp_obj <- ppp(x=unlist(xcent), y=unlist(ycent), window=W_alpha ) 

###### Run some basic spatial statistics from spatstat package #########

#Apply the allstats
ppp_stats <- allstats(ppp_obj)
plot(ppp_stats)

#Apply Pair Correlation Function (PCF)
ppp_pcf <- pcf(ppp_obj)
plot(ppp_pcf)

#Apply Nearest Neighbor (NN) Distances
ppp_nn <- nndist(ppp_obj)
hist(ppp_nn, breaks =40)


