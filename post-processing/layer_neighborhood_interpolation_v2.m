function layer_neighborhood_interpolation_v2(preds,layer_1,layer_23,layer_4,layer_5,layer_6,im,im_mask,centroids,centroids_full,features_full,cortical_depth,output_folder)
    %centroids_full_new=[];
    % 20 earlier
    for i=1:size(centroids_full)
        if im_mask(centroids_full(i,2),centroids_full(i,1))>0
            cortical_depth_query=features_full(i,1);
            [nn,~]=knnsearch(cortical_depth',cortical_depth_query,'K',15);
            d_nn=sqrt(double((centroids_full(i,1)-centroids(1,nn)).^2 + (centroids_full(i,2)-centroids(2,nn)).^2));
            wt_nn=d_nn/sum(d_nn);
            
            preds_nn=preds(nn);
            probs_query=[0,0,0,0]; 
            
            for j=1:size(layer_23,2)
                probs_query(1)=probs_query(1)+sum(wt_nn(preds_nn==layer_23(j)));
            end
            
            for j=1:size(layer_4,2)
                probs_query(2)=probs_query(2)+sum(wt_nn(preds_nn==layer_4(j)));
            end
            
            for j=1:size(layer_5,2)
                probs_query(3)=probs_query(3)+sum(wt_nn(preds_nn==layer_5(j)));
            end
            
            for j=1:size(layer_6,2)
                probs_query(4)=probs_query(4)+sum(wt_nn(preds_nn==layer_6(j)));
            end
            
            [~,v]=max(probs_query);
            labels_full(i)=v;
            
        end
    end
    
    ids_23=[];
    for i=1:size(layer_23,2)
       ids_23=[ids_23;find(preds==layer_23(i))];
    end
       
    ids_4=[];
    for i=1:size(layer_4,2)
       ids_4=[ids_4;find(preds==layer_4(i))];
    end
    
    ids_5=[];
    for i=1:size(layer_5,2)
       ids_5=[ids_5;find(preds==layer_5(i))];
    end
    
    ids_6=[];
    for i=1:size(layer_6,2)
       ids_6=[ids_6;find(preds==layer_6(i))];
    end
    close all;
    imshow(im);
    hold on;
    
    h_23=plot(centroids_full(labels_full==1,1),centroids_full(labels_full==1,2),'o','Color','r','MarkerSize',1);
    set(h_23, 'markerfacecolor', get(h_23, 'color'));
    hold on;
    
    
    h_4=plot(centroids_full(labels_full==2,1),centroids_full(labels_full==2,2),'o','Color','g','MarkerSize',1);
    set(h_4, 'markerfacecolor', get(h_4, 'color'));
    hold on;
    
    
    h_5=plot(centroids_full(labels_full==3,1),centroids_full(labels_full==3,2),'o','Color','y','MarkerSize',1);
    set(h_5, 'markerfacecolor', get(h_5, 'color'));
    hold on;
    
    h_6=plot(centroids_full(labels_full==4,1),centroids_full(labels_full==4,2),'o','Color','b','MarkerSize',1);
    set(h_6, 'markerfacecolor', get(h_6, 'color'));
   
    saveas(gcf,fullfile(output_folder,strcat('merged_layers_interpolated.png')));
    
    close all;
    [W,H, ~]=size(im);
    clear im;
    
    %%saving new hulls
    x=double(centroids_full(labels_full==1,1));
    y=double(centroids_full(labels_full==1,2));
    k = boundary(x,y,1.0);
    bw=poly2mask(x(k),y(k),double(W),double(H));
    imwrite(bw,fullfile(output_folder,'hulls','hull_layer23_post_interpolation.png'));
    
    x=double(centroids_full(labels_full==2,1));
    y=double(centroids_full(labels_full==2,2));
    k = boundary(x,y,1.0);
    bw=poly2mask(x(k),y(k),double(W),double(H));
    imwrite(bw,fullfile(output_folder,'hulls','hull_layer4_post_interpolation.png'));
        
    x=double(centroids_full(labels_full==3,1));
    y=double(centroids_full(labels_full==3,2));
    k = boundary(x,y,1.0);
    bw=poly2mask(x(k),y(k),double(W),double(H));
    imwrite(bw,fullfile(output_folder,'hulls','hull_layer5_post_interpolation.png'));
        
    x=double(centroids_full(labels_full==4,1));
    y=double(centroids_full(labels_full==4,2));
    k = boundary(x,y,1.0);
    bw=poly2mask(x(k),y(k),double(W),double(H));
    imwrite(bw,fullfile(output_folder,'hulls','hull_layer6_post_interpolation.png'));
        
%     h_23=plot(centroids(1,ids_23),centroids(2,ids_23),'o','Color','r','MarkerSize',1);
%     set(h_23, 'markerfacecolor', get(h_23, 'color'));
%     hold on;
%         
%     h_4=plot(centroids(1,ids_4),centroids(2,ids_4),'o','Color','g','MarkerSize',1);
%     set(h_4, 'markerfacecolor', get(h_4, 'color'));
%     hold on;
%     
%     h_5=plot(centroids(1,ids_5),centroids(2,ids_5),'o','Color','y','MarkerSize',1);
%     set(h_5, 'markerfacecolor', get(h_5, 'color'));
%     hold on;
%     
%     h6=plot(centroids(1,ids_6),centroids(2,ids_6),'o','Color','b','MarkerSize',1);
%     set(h_6, 'markerfacecolor', get(h_6, 'color'));
    
end

