function layer_neighborhood_interpolation(preds,layer_1,layer_23,layer_4,layer_5,layer_6,im,im_mask,centroids,centroids_full,features_full,cortical_depth,output_folder)
    centroids_full_new=[];
    labels_full_new=[];
    for i=1:size(centroids_full)
        if im_mask(centroids_full(i,2),centroids_full(i,1))>0
            [nn,d_nn]=knnsearch(centroids',centroids_full(i,:),'K',21);
            cortical_depth_nn=cortical_depth(nn);
            cortical_depth_query=features_full(i,1);
            nn_filtered=nn(abs(cortical_depth_nn-cortical_depth_query)<=200);
            preds_nn=preds(nn_filtered);
            preds_nn_new=zeros(size(preds_nn));
            for j=1:size(layer_1,2)
                preds_nn_new(preds_nn==layer_1(j))=1;
            end
            for j=1:size(layer_23,2)
                preds_nn_new(preds_nn==layer_23(j))=2;
            end
            for j=1:size(layer_4,2)
                preds_nn_new(preds_nn==layer_4(j))=3;
            end
            for j=1:size(layer_5,2)
                preds_nn_new(preds_nn==layer_5(j))=4;
            end
            for j=1:size(layer_6,2)
                preds_nn_new(preds_nn==layer_6(j))=5;
            end
            preds_nn_filter=preds_nn_new(preds_nn_new~=0);
            n=histc(preds_nn_filter,1:5);
            [yy,ii]= sort(n,'descend');
            if length(preds_nn_filter)
                if ii(1)~=0
                    centroids_full_new=[centroids_full_new;centroids_full(i,:)];
                    labels_full_new=[labels_full_new;ii(1)];
                end 
            end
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
    
    h_23=plot(centroids_full_new(labels_full_new==2,1),centroids_full_new(labels_full_new==2,2),'o','Color','r','MarkerSize',1);
    set(h_23, 'markerfacecolor', get(h_23, 'color'));
    hold on;
    
    
    h_4=plot(centroids_full_new(labels_full_new==3,1),centroids_full_new(labels_full_new==3,2),'o','Color','g','MarkerSize',1);
    set(h_4, 'markerfacecolor', get(h_4, 'color'));
    hold on;
    
    
    h_5=plot(centroids_full_new(labels_full_new==4,1),centroids_full_new(labels_full_new==4,2),'o','Color','y','MarkerSize',1);
    set(h_5, 'markerfacecolor', get(h_5, 'color'));
    hold on;
    
    h_6=plot(centroids_full_new(labels_full_new==5,1),centroids_full_new(labels_full_new==5,2),'o','Color','b','MarkerSize',1);
    set(h_6, 'markerfacecolor', get(h_6, 'color'));
   
    saveas(gcf,fullfile(output_folder,strcat('merged_layers_interpolated.png')));
     
    h_23=plot(centroids(1,ids_23),centroids(2,ids_23),'o','Color','r','MarkerSize',1);
    set(h_23, 'markerfacecolor', get(h_23, 'color'));
    hold on;
        
    h_4=plot(centroids(1,ids_4),centroids(2,ids_4),'o','Color','g','MarkerSize',1);
    set(h_4, 'markerfacecolor', get(h_4, 'color'));
    hold on;
    
    h_5=plot(centroids(1,ids_5),centroids(2,ids_5),'o','Color','y','MarkerSize',1);
    set(h_5, 'markerfacecolor', get(h_5, 'color'));
    hold on;
    
    h6=plot(centroids(1,ids_6),centroids(2,ids_6),'o','Color','b','MarkerSize',1);
    set(h_6, 'markerfacecolor', get(h_6, 'color'));
    
end

