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
library(reticulate)

setwd("C:/Users/minsu/Desktop/Huse_Kannan_Lab/Immunotherapy_Spatial_Analysis")

'%not in%' <- function(x,y)!('%in%'(x,y))

np <- import("numpy")
# data reading
mat <- np$load(paste("data_Kfunc\\", "23_centroids_layer.npy", sep = ''))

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

generate_alphahull_owin <- function(cl, a=10000) {
  alphahull <- ahull(cl, alpha = a)
  plot(cl, pch = 19, col = "darkseagreen")
  
  lines_1 <- ahull2lines(alphahull)
  
  xhullcoords <- vector()
  yhullcoords <- vector()
  mylines <- lines_1@lines[[1]]@Lines
  
  ### PROBLEM: Take a set of lines and then order them into points
  #lineorder <- ordermylines(mylines)
  #for (l in lineorder) {...}
  
  lineorder <- order_mylines(mylines)
  
  for (l in lineorder) {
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
  
  W_alpha <- owin(poly=list(x=xhullcoords_cc, y=yhullcoords_cc)) #create poly window using x,y
  return(W_alpha)
}

order_mylines <- function(mylines) {
  myorder <- vector()
  anacondax <- mylines[[1]]@coords[,1]
  anaconday <- mylines[[1]]@coords[,2]
  k <- length(mylines)
  remain <- 1:k
  myorder = c(myorder, 1)
  if( k == 1 ){
    return(myorder)
  }
  
  revme <- FALSE
  
  # keep adding lines until ALL lines are in there
  while(length(myorder) < k){
    
    best <- 1
    mindist <- 1000000000
    
    # get the last point of most recent line
    last_idx <- myorder[length(myorder)]
    n0 <- length(mylines[[last_idx]]@coords[,1])
    myx <- mylines[[last_idx]]@coords[n0,1]
    myy <- mylines[[last_idx]]@coords[n0,2]

    if (revme){
      myx <- mylines[[last_idx]]@coords[1,1]
      myy <- mylines[[last_idx]]@coords[1,2]
    }
    
    revme <- FALSE
    
    # add the next vector in the BACK: 1 -> v2 -> v3
    for (i in 2:k){
      if (i %not in% myorder){
        newx <- mylines[[i]]@coords[1,1]
        newy <- mylines[[i]]@coords[1,2]
        
        dist <- sqrt((myx - newx)^2 + (myy - newy)^2)
        if (dist < mindist) {
          mindist <- dist
          best <- i
        }
      }
    }
    
    for (i in 2:k){
      if (i %in% myorder == FALSE){
        n <- length(mylines[[i]]@coords[,1])
        newx <- mylines[[i]]@coords[n,1]
        newy <- mylines[[i]]@coords[n,2]
        
        dist <- sqrt((myx - newx)^2 + (myy - newy)^2)
        if (dist < mindist) {
          rev <- TRUE
          mindist <- dist
          best <- i
        }
      }
    }
    
    #pick the correct "line" to add
    myorder <- c(myorder, best)
    
    chunkx <- mylines[[best]]@coords[,1]
    chunky <- mylines[[best]]@coords[,2]
    
    if (revme) {
      chunkx <- rev(chunkx)
      chunky <- rev(chunky)
    }
    anacondax <- c(anacondax, chunkx)
    anaconday <- c(anaconday, chunky)
  }
  
  return(myorder)
  
}







directory_path <- "C:\\Users\\minsu\\Desktop\\Huse_Kannan_Lab\\Immunotherapy_Spatial_Analysis\\"
folder_Kfunc_path <- paste(directory_path, "data_Kfunc\\", sep = '')

flist_kfunc <- list.files(path = folder_Kfunc_path)
print(flist_kfunc)


#Use these for ppp object creation
cent_layer_23 <-  npyLoad(paste("data_Kfunc\\", "23_centroids_layer.npy", sep = ''), "integer")
cent_layer_4 <-  npyLoad(paste("data_Kfunc\\", "4_centroids_layer.npy", sep = ''), "integer")
cent_layer_5 <-  npyLoad(paste("data_Kfunc\\", "5_centroids_layer.npy", sep = ''), "integer")
cent_layer_6 <-  npyLoad(paste("data_Kfunc\\", "6_centroids_layer.npy", sep = ''), "integer")

hull_23 <-  npyLoad(paste("data_Kfunc\\", "23_hull_points.npy", sep = ''), "integer")
hull_4 <- npyLoad(paste("data_Kfunc\\","4_hull_points.npy", sep = ''), "integer")
hull_5 <- npyLoad(paste("data_Kfunc\\","5_hull_points.npy", sep = ''), "integer")
hull_6 <- npyLoad(paste("data_Kfunc\\","6_hull_points.npy", sep = ''), "integer")


# Create the ppp objects from hull and points in numpy form
hullz <- list(hull_23, hull_4, hull_5, hull_6)
cent_layerz <- list(cent_layer_23, cent_layer_4, cent_layer_5, cent_layer_6)
myppps <- list()

#ppp_objs <- vector(mode = "list", length = length(cent_layerz))
for(k in 1:length(cent_layerz)) {
  hull <- hullz[[k]]
  xlist <- unlist(rev(hull[,1]))
  ylist <- unlist(rev(hull[,2]))
  
  cent_layer <- cent_layerz[[k]]
  xcent <- unlist(cent_layer[,1])
  ycent <- unlist(cent_layer[,2])
  
  W_convex <- generate_convexhull_owin(cent_layer)
  #W_convex <- owin(poly=list(x=xlist, y=ylist)) #create poly window using x,y
  ppp_obj <- ppp(x=unlist(xcent), y=unlist(ycent), window=W_convex )
  myppps[[k]] <- ppp_obj
  
}

for(k in 1:length(myppps)){
  myppp <- myppps[[k]]
  g <- pcf(myppp)
  plot(g)
}


a <- c(17000,50000,8000,30000)
for(k in 1:length(cent_layerz)) {
  hull <- hullz[[k]]
  xlist <- unlist(rev(hull[,1]))
  ylist <- unlist(rev(hull[,2]))
  
  cent_layer <- cent_layerz[[k]]
  xcent <- unlist(cent_layer[,1])
  ycent <- unlist(cent_layer[,2])
  
  W_alpha <- generate_alphahull_owin(cent_layer, a[k])
  #W_convex <- owin(poly=list(x=xlist, y=ylist)) #create poly window using x,y
  ppp_obj <- ppp(x=unlist(xcent), y=unlist(ycent), window=W_alpha )
  myppps[[k]] <- ppp_obj
  
}
for(k in 1:length(myppps)){
  print(k)
  myppp <- myppps[[k]]
  g <- pcf(myppp)
  plot(g)
}
plot(myppps[[1]])
plot(myppps[[2]])
plot(myppps[[3]])
plot(myppps[[4]])


rz <- vector()
isoz <- vector()
kz <- vector()
for(k in 1:length(myppps)){
  print(k)
  if (k != 2) {
    myppp <- myppps[[k]]
    g <- pcf(myppp)
    rz <- c(rz, g[["r"]])
    isoz <- c(isoz, g[["iso"]])
    kz <- c(kz, rep(k, length(g[["r"]])))
  }
}
k = 3939
rz <- c(rz, g[["r"]])
isoz <- c(isoz, g[["theo"]])
kz <- c(kz, rep(k, length(g[["r"]])))


data_pcf <- data.frame(x = rz, value = isoz, centroid_layer = as.factor(kz))
ggplot(data = data_pcf, aes(x=x, y=value)) + geom_line(aes(color = centroid_layer)) +
  ggtitle("PCF for different centroid layers") +
  xlab("r (pixels)") +
  ylab("PCF value g(r)") + 
  scale_colour_manual(labels = c("layer23", "layer5", "layer6", "theo"),
                      values = c("red","blue","black","green")) +
  xlim(0,500) + ylim(0,2)




for(k in 1:length(myppps)){
  print(k)
  myppp <- myppps[[k]]
  K <- Kest(myppps[[k]])
  plot(K)
}
k1 <- Kest(myppps[[1]])
k3 <- Kest(myppps[[3]])
k4 <- Kest(myppps[[4]])

plot(k1, log="y")
plot(k3)
plot(k4)

yhi <- yhi[[1]]
ylow <- ylow[[1]]
df <- data.frame(rseq,yhi,ylow)
s1 <- paste0("Pointwise average ",curve," wrt ")
s2 <- paste0("CD3CD45RO high and CD3CD45RO low for marker ", mark)
s3 <- paste0(curve," function average")
titlez <- paste0(s1,s2)
ggplot(df[["data"]], aes(x=rseq)) +
  geom_line(aes(y = yhi, color = "CD3CD45RO high")) +
  geom_line(aes(y = ylow, color = "CD3CD45RO low")) +
  labs(x = "Distance (micrometers)", y = s3) +
  scale_colour_manual("", 
                      breaks = c("CD3CD45RO high", "CD3CD45RO low"),
                      values = c("red","blue")) +
  ggtitle(titlez) 


plot(x=k1[["r"]],y=k1[["iso"]], log="y")
plot(x=k1[["r"]],y=k1[["theo"]], log="y")


plot(Kest(myppps[[1]]), log="y")
plot(Kest(myppps[[3]]), log="y")
plot(Kest(myppps[[4]]), log="y")

####### Spatial Statistics

sample_ppp <- myppps[[1]]

# K function ch7
KK <- Kest(sample_ppp)
plot(KK)

# pair correlation function (PCF)
g <- pcf(sample_ppp)
plot(g)

# G function nearest neighbor
Gs <- Gest(sample_ppp)
plot(Gs)






##### Final ppp object check

xpoints <- cent_layer_23[,1] #interior x-coords
ypoints <- cent_layer_23[,2] #interior y-coords
plot(xpoints,ypoints)

xhull <- unlist(rev(hull_23[,1]))
yhull <- unlist(rev(hull_23[,2]))
W <- owin(poly=list(x=xhull,y=yhull))
plot(W, col="blue", axes=TRUE)





###### Actual Test Code

convexhull <- chull(cent_layer_23)
# plot the data points
plot(cl_23, pch = 19, col = "darkseagreen")
hull_pts <- c(convexhull, convexhull[1])
# plot the convex hull
lines(cl_23[hull_pts, ], col = "magenta")

convexhull_cc <- rev(convexhull)
hull_23_mod_convex <- cl_23[convexhull_cc,]
x23_convex <- unlist(hull_23_mod_convex[,1])
y23_convex <- unlist(hull_23_mod_convex[,2])

W_convex <- owin(poly=list(x=x23_convex, y=y23_convex)) #create poly window using x,y
is.polygonal(W_convex) #TRUE: the owin object is CLEARLY polygonal
ppp_test <- ppp(x=c(0.2), y=c(0.03), window=W_convex )
ppp_test <- ppp(x=unlist(xpoints318), y=unlist(ypoints318), window=W_convex )

xtest = 0:10
ytest = 0:10


####### Test my alpha hull workflow

alphahull <- ahull(cl_23, alpha = 0.05)
plot(cl_23, pch = 19, col = "darkseagreen")
plot(alphahull, col = "magenta", add = TRUE)

ashape2poly <- function(ashape){
  # Convert node numbers into characters
  ashape$edges[,1] <- as.character(ashape$edges[,1])
  ashape_graph <- graph_from_edgelist(ashape$edges[,1:2], directed = FALSE)
  if (!is.connected(ashape_graph)) {
    stop("Graph not connected")
  }
  if (any(degree(ashape_graph) != 2)) {
    stop("Graph not circular")
  }
  if (clusters(ashape_graph)$no > 1) {
    stop("Graph composed of more than one circle")
  }
  # Delete one edge to create a chain
  cut_graph <- ashape_graph - E(ashape_graph)[1]
  # Find chain end points
  ends = names(which(degree(cut_graph) == 1))
  path = get.shortest.paths(cut_graph, ends[1], ends[2])$vpath[[1]]
  # this is an index into the points
  pathX = as.numeric(V(ashape_graph)[path]$name)
  # join the ends
  pathX = c(pathX, pathX[1])
  return(pathX)
}
alphashape_1 <- ashape(cl, alpha = 0.05)
alphapoly_1 <- ashape2poly(alphashape_1)
plot(iris_sepals, pch = 19, col = "darkseagreen")
# show the original alpha shape
plot(alphashape_1, lwd = 5, col = "gray", add = TRUE)
# plot the new polygon
lines(iris_sepals[alphapoly_1, ], col = "magenta")




poly_ahull <- ashape2poly(alphahull)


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

alphahull <- ahull(cl_23, alpha = 0.05)

lines_1 <- ahull2lines(alphahull)
# the result is a SpatialLines object
class(lines_1)
## [1] "SpatialLines"
## attr(,"package")
## [1] "sp"

plot(cl_23, pch = 19, col = "darkseagreen")
# show the original alpha shape
plot(alphahull, lwd = 5, col = "gray", add = TRUE)
# plot the new polygon
plot(lines_1, col = "magenta", add = TRUE)

xhullcoords <- vector()
yhullcoords <- vector()
# lines_1@lines[[1]]@Lines[[1]]@coords[,1]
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

plot(x=xhullcoords_1, y=yhullcoords_1)



#### FUNCTION TESTING
cl <- cent_layer_4

alphahull <- ahull(cl, alpha = 5000)
plot(cl, pch = 19, col = "darkseagreen")
lines_1 <- ahull2lines(alphahull)
plot(alphahull, lwd = 5, col = "gray", add = TRUE)
plot(lines_1, col = "magenta", add = TRUE)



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




