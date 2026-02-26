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
library(stringi)
library(reticulate)

#use reticulate

###### Functions that computes alpha hull window given centroid layer matrix - Run all 3 #######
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


setwd("C:\\Users\\ee11b\\Layer_Clustering\\matlab_codes\\matlab_codes\\Semisupervised_clustering_v3\\Spatstat")

'%not in%' <- function(x,y)!('%in%'(x,y))

directory_path <- "C:\\Users\\ee11b\\Layer_Clustering\\matlab_codes\\matlab_codes\\new_results"
brains<-list.files(path=directory_path)

#\\results_G2_BR#22_HC_13L_new_v3\\pointpatterns"

for (brain in brains) {
  points_brain <-paste(directory_path,brain,"pointpatterns\\",sep="\\")
  for (x in 0:3){
    for (side in c("L","R")){
      last_name<-paste(substr(brain,start=9,stop=23),'_',side,' CTX ',format(round(x, 2), nsmall = 0),' mask.npy',sep="")
      
      cent23_filename <-paste('centroids_23_',last_name, sep="")
      cent4_filename <-paste('centroids_4_',last_name, sep="")
      cent5_filename <-paste('centroids_5_',last_name, sep="")
      cent6_filename <-paste('centroids_6_',last_name, sep="")
      
      cent_layer_23 <-  np$load(paste(points_brain,cent23_filename,sep = ""))
      cent_layer_4 <-  np$load(paste(points_brain,cent4_filename,sep = ""))
      cent_layer_5 <-  np$load(paste(points_brain,cent5_filename,sep = ""))
      cent_layer_6 <-  np$load(paste(points_brain,cent6_filename,sep = ""))
      
      bnd23_filename <-paste('boundary_23_',last_name, sep="")
      bnd4_filename <-paste('boundary_4_',last_name, sep="")
      bnd5_filename <-paste('boundary_5_',last_name, sep="")
      bnd6_filename <-paste('boundary_6_',last_name, sep="")
      
      hull_23 <-  np$load(paste(points_brain,bnd23_filename,sep = ""))
      hull_4 <-  np$load(paste(points_brain,bnd4_filename,sep = ""))
      hull_5 <-  np$load(paste(points_brain,bnd5_filename,sep = ""))
      hull_6 <-  np$load(paste(points_brain,bnd6_filename,sep = ""))
      
      xcent_23 <- unlist(cent_layer_23[,1])
      ycent_23 <- unlist(cent_layer_23[,2])
      
      w_alpha_23<-generate_alphahull_owin(cent_layer_23,1000)
      
      xcent_4 <- unlist(cent_layer_4[,1])
      ycent_4 <- unlist(cent_layer_4[,2])
      
      w_alpha_4<-generate_alphahull_owin(cent_layer_4,1000)
      
      xcent_5 <- unlist(cent_layer_5[,1])
      ycent_5 <- unlist(cent_layer_5[,2])
      
      w_alpha_5<-generate_alphahull_owin(cent_layer_5,1000)
      
      xcent_6 <- unlist(cent_layer_6[,1])
      ycent_6 <- unlist(cent_layer_6[,2])
      
      w_alpha_6<-generate_alphahull_owin(cent_layer_6,1000)
      
      ppp_obj_23 <- ppp(x=unlist(xcent_23), y=unlist(ycent_23), window=w_alpha_23 ) 
      ppp_obj_4  <- ppp(x=unlist(xcent_4), y=unlist(ycent_4), window=w_alpha_4 ) 
      ppp_obj_5  <- ppp(x=unlist(xcent_5), y=unlist(ycent_5), window=w_alpha_5 ) 
      ppp_obj_6  <- ppp(x=unlist(xcent_6), y=unlist(ycent_6), window=w_alpha_6 ) 
      
      
      ppps <- list()
      
      ppps[[1]]<-ppp_obj_23
      ppps[[2]]<-ppp_obj_4
      ppps[[3]]<-ppp_obj_5
      ppps[[4]]<-ppp_obj_6
      
      
      rz <- vector()
      isoz <- vector()
      kz <- vector()
      for(k in 1:length(ppps)){
        print(k)
        #if (k != 2) { Remove 4
        myppp <- ppps[[k]]
        g <- pcf(myppp)
        rz <- c(rz, g[["r"]])
        isoz <- c(isoz, g[["iso"]])
        kz <- c(kz, rep(k, length(g[["r"]])))
        #}
      }
      
      k = 3939
      rz <- c(rz, g[["r"]])
      isoz <- c(isoz, g[["theo"]])
      kz <- c(kz, rep(k, length(g[["r"]])))
      
      um_per_pixel<-0.325
      
      data_pcf <- data.frame(x = rz*um_per_pixel, value = isoz, cortical_layer = as.factor(kz))
      
      save_name<-paste(substr(last_name,start=1,stop=nchar(last_name)-4),"_PCF",sep = "")
      
      save_name_1<-paste(save_name,"_250.pdf",sep="")
      save_name_2<-paste(save_name,"_100.pdf",sep="")
      save_name_3<-paste(save_name,"_50.pdf",sep="")
      
      
      plot1=ggplot(data = data_pcf, aes(x=x, y=value)) + geom_line(aes(color = cortical_layer)) +
        ggtitle("Pair Correlation for neurons in cortical layers") +
        xlab(expression(paste("r (", mu, "m)"))) +
        ylab("PCF value g(r)") + 
        scale_colour_manual(labels = c("Layer 2+3", "Layer 4", "Layer 5", "Layer 6", "Theoretical"),
                            values = c("red", "blue","magenta","green","black")) +
        xlim(0,250) + ylim(0,2)
      

      plot2=ggplot(data = data_pcf, aes(x=x, y=value)) + geom_line(aes(color = cortical_layer)) +
        ggtitle("Pair Correlation for neurons in cortical layers") +
        xlab(expression(paste("r (", mu, "m)"))) +
        ylab("PCF value g(r)") + 
        scale_colour_manual(labels = c("Layer 2+3", "Layer 4", "Layer 5", "Layer 6", "Theoretical"),
                            values = c("red", "blue","magenta","green","black")) +
        xlim(0,100) + ylim(0,2)
      
      
      plot3=ggplot(data = data_pcf, aes(x=x, y=value)) + geom_line(aes(color = cortical_layer)) +
        ggtitle("Pair Correlation for neurons in cortical layers") +
        xlab(expression(paste("r (", mu, "m)"))) +
        ylab("PCF value g(r)") + 
        scale_colour_manual(labels = c("Layer 2+3", "Layer 4", "Layer 5", "Layer 6", "Theoretical"),
                            values = c("red", "blue","magenta","green","black")) +
        xlim(0,50) + ylim(0,2)
      
      
      pdf(file=paste(points_brain,save_name_1,sep=""))
      print(plot1)
      dev.off()
      
      pdf(file=paste(points_brain,save_name_2,sep=""))
      print(plot2)
      dev.off()
      
      pdf(file=paste(points_brain,save_name_3,sep=""))
      print(plot3)
      dev.off()
      
    }
  }
}

