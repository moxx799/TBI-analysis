function [layer_1,layer_23,layer_4,layer_5,layer_6] = post_processing_layers(cortical_depth,call,preds_clean,probs_clean,plotColors,im1,output_folder,classification_table)
    tic
    unique_preds=unique(preds_clean);
    merging_done='n';
    while merging_done=='n' || merging_done=='N'
        close all;
        %% show clusters
        figure;
        k=ceil(sqrt(length(unique_preds)));
        c=ceil(length(unique_preds)/k);
        r=ceil(length(unique_preds)/c);
        plotcnt=1;
        clf;
        for i=1:length(unique_preds)
            subplot_tight(c,r,plotcnt);
            imshow(im1);
            hold on
            call_i=call(:,preds_clean==unique_preds(i));
            h1=plot(call_i(1,:),call_i(2,:),'o','Color',plotColors(unique_preds(i),:),'MarkerSize',1);
            %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
            set(h1, 'markerfacecolor', get(h1, 'color'));
            title(['Cluster ',num2str(unique_preds(i))]);
            plotcnt=plotcnt+1;
        end
        set(gcf,'units','normalized','outerposition',[0 0 1 1]);
        saveas(gcf,fullfile(output_folder,strcat('final_clusters.png')));
        
        %preds final : 0-> Layer 1, 1-> Layer 2+3, 2-> Layer 4, 3-> Layer 5, 4-> Layer 6 
       %% save the final layers
       ids_1=[];
       ids_23=[];
       ids_4=[];
       ids_5=[];
       ids_6=[];
       layers_final=[];  % final predictions (layer labels, 0 to 4
       clusters_final=[];
       ids_all=[];

       %% merge clusters to layers
       layer_1=input('Enter array of cluster ids for layer 1');
        
       len=0;
       for i=1:size(layer_1,2)
           ids_1=[ids_1;find(preds_clean==layer_1(i))];
           len=len+size(find(preds_clean==layer_1(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layer_1(i))];
       end
       
        figure; 
        
        imshow(im1);
        hold on;
        h=plot(call(1,ids_1),call(2,ids_1),'o','Color','c','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h, 'markerfacecolor', get(h, 'color'));
        title('Layer 1');
        
       layers_final=[layers_final,0*ones(1,len)];
       
       layer_23=input('Enter array of cluster ids for layer 2+3');
       len=0;
       for i=1:size(layer_23,2)
           ids_23=[ids_23;find(preds_clean==layer_23(i))];
           len=len+size(find(preds_clean==layer_23(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layer_23(i))];
       end
       
       figure;
        
        imshow(im1);
        hold on;
        h=plot(call(1,ids_23),call(2,ids_23),'o','Color','r','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h, 'markerfacecolor', get(h, 'color'));
        title('Layer 2+3');
       layers_final=[layers_final,1*ones(1,len)];
       
       layer_4=input('Enter array of cluster ids for layer 4');  
       len=0;
       for i=1:size(layer_4,2)
           ids_4=[ids_4;find(preds_clean==layer_4(i))];
           len=len+size(find(preds_clean==layer_4(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layer_4(i))];
       end
       
       figure;
        
        imshow(im1);
        hold on;
        h=plot(call(1,ids_4),call(2,ids_4),'o','Color','g','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h, 'markerfacecolor', get(h, 'color'));
        title('Layer 4');
        
       layers_final=[layers_final,2*ones(1,len)];
       
       layer_5=input('Enter array of cluster ids for layer 5');

       len=0;
       for i=1:size(layer_5,2)
           ids_5=[ids_5;find(preds_clean==layer_5(i))];
           len=len+size(find(preds_clean==layer_5(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layer_5(i))];
       end
       
        figure;
        
        imshow(im1);
        hold on;
        h=plot(call(1,ids_5),call(2,ids_5),'o','Color','y','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h, 'markerfacecolor', get(h, 'color'));
        title('Layer 5');
        
       layers_final=[layers_final,3*ones(1,len)];
       
       layer_6=input('Enter array of cluster ids for layer 6');

       len=0;
       for i=1:size(layer_6,2)
           ids_6=[ids_6;find(preds_clean==layer_6(i))];
           len=len+size(find(preds_clean==layer_6(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layer_6(i))];
       end
       
        
        figure;
        imshow(im1);
        hold on;
        h=plot(call(1,ids_6),call(2,ids_6),'o','Color','b','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h, 'markerfacecolor', get(h, 'color'));
        title('Layer 6');
        
       layers_final=[layers_final,4*ones(1,len)];
       
       ids_all=[ids_1;ids_23;ids_4;ids_5;ids_6];
       
       
       
        figure;
        width=1500;
        height=1000;
        set(gcf,'position',[1,1,width,height])
        imshow(im1);
        hold on;
        h1=plot(call(1,ids_1),call(2,ids_1),'o','Color','c','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h1, 'markerfacecolor', get(h1, 'color'));
        hold on;
        h23=plot(call(1,ids_23),call(2,ids_23),'o','Color','r','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h23, 'markerfacecolor', get(h23, 'color'));
        hold on;
        h4=plot(call(1,ids_4),call(2,ids_4),'o','Color','g','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h4, 'markerfacecolor', get(h4, 'color'));
        hold on;
        h5=plot(call(1,ids_5),call(2,ids_5),'o','Color','y','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h5, 'markerfacecolor', get(h5, 'color'));
        hold on;
        h6=plot(call(1,ids_6),call(2,ids_6),'o','Color','b','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h6, 'markerfacecolor', get(h6, 'color'));
        saveas(gcf,fullfile(output_folder,strcat('merged_layers.png')));
        merging_done=input('Is merging done? (Enter y/n)','s');
        
       writeNPY(layer_1,fullfile(output_folder,'layer_1_clusters.npy'));
       writeNPY(layer_23,fullfile(output_folder,'layer_23_clusters.npy'));
       writeNPY(layer_4,fullfile(output_folder,'layer_4_clusters.npy'));
       writeNPY(layer_5,fullfile(output_folder,'layer_5_clusters.npy'));
       writeNPY(layer_6,fullfile(output_folder,'layer_6_clusters.npy'));
        
    end

    %extend
    ids_left=setdiff(1:size(call,2),ids_all);

    centroids_full_new=[];
    labels_full_new=[];
    for i=1:length(ids_left)
        [nn,d_nn]=knnsearch(call(:,ids_all)',call(:,ids_left(i))','K',21);
        %remove self
        nn=nn(2:end);
        d_nn=d_nn(2:end);
        cortical_depth_nn=cortical_depth(ids_all(nn));
        cortical_depth_query=cortical_depth(ids_left(i));
        nn_filtered=nn(abs(cortical_depth_nn-cortical_depth_query)<=250);
        preds_nn=preds_clean(ids_all(nn_filtered));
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
                centroids_full_new=[centroids_full_new;call(:,ids_left(i))];
                labels_full_new=[labels_full_new;ii(1)];
%                 if ii(1)==1
%                     ids_23=[ids_23;ids_left(i)];
%                 else if ii(1)==2
%                         ids_4=[ids_4;ids_left(i)];
%                     else if ii(1)==3
%                             ids_5=[ids_5;ids_left(i)];
%                         else
%                             ids_6=[ids_6;ids_left(i)];
%                         end
%                     end
%                 end
            end
        end 
    end

    
       probs_1=zeros(size(clusters_final,1),1);
       probs_23=zeros(size(clusters_final,1),1);
       probs_4=zeros(size(clusters_final,1),1);
       probs_5=zeros(size(clusters_final,1),1);
       probs_6=zeros(size(clusters_final,1),1);
       
       if ~isempty(layer_1)
           [a,~]=max(probs_clean(ids_all,layer_1),[],2);
           probs_1=a;
       end
       
       if ~isempty(layer_23)
           [a,~]=max(probs_clean(ids_all,layer_23),[],2);
           probs_23=a;
       end
       
       if ~isempty(layer_4)
           [a,~]=max(probs_clean(ids_all,layer_4),[],2);
            probs_4=a;
       end
       
       if ~isempty(layer_5)
            [a,~]=max(probs_clean(ids_all,layer_5),[],2);
            probs_5=a;
       end

       if ~isempty(layer_6)
            [a,~]=max(probs_clean(ids_all,layer_6),[],2);
            probs_6=a;
       end
       
       probs_all=[probs_1,probs_23,probs_4,probs_5,probs_6];
       sum_probs=sum(probs_all,2);
       
       probs_all_nr=probs_all./sum_probs;
     
       %saving the points and cluster and layer labels
       writeNPY(call(:,ids_all),fullfile(output_folder,'centroids_final.npy'));
       writeNPY(clusters_final,fullfile(output_folder,'cluster_labels_final.npy'));
       writeNPY(layers_final,fullfile(output_folder,'layer_labels_final.npy'));
       writeNPY(probs_clean(ids_all,:),fullfile(output_folder,'probs_final.npy'));
       
       writeNPY(probs_1,fullfile(output_folder,'probs_layer_1_final.npy'));
       writeNPY(probs_23,fullfile(output_folder,'probs_layer_23_final.npy'));
       writeNPY(probs_4,fullfile(output_folder,'probs_layer_4_final.npy'));
       writeNPY(probs_5,fullfile(output_folder,'probs_layer_5_final.npy'));
       writeNPY(probs_6,fullfile(output_folder,'probs_layer_6_final.npy'));
       writeNPY(probs_all_nr,fullfile(output_folder,'probs_layers_final.npy'));
%      
       writeNPY(call,fullfile(output_folder,'centroids_full.npy'));
       writeNPY(preds_clean,fullfile(output_folder,'preds_full.npy'));
       writeNPY(probs_clean,fullfile(output_folder,'probs_final.npy'));
       
       %allocating to other points
%        ids_remaining=setdiff(1:size(call,2),ids_all);
%        probs_1=sum(probs_clean(ids_remaining,layer_1),2);
%        probs_23=sum(probs_clean(ids_remaining,layer_23),2);
%        probs_4=sum(probs_clean(ids_remaining,layer_4),2);
%        probs_5=sum(probs_clean(ids_remaining,layer_5),2);
%        probs_6=sum(probs_clean(ids_remaining,layer_6),2);
%        probs_clusters_rem=[probs_1,probs_23,probs_4,probs_5,probs_6];
%        
%        [~,b]=max(probs_clusters_rem');
%        
%        for i=1:length(ids_remaining)
%            if b(i)==1
%                ids_1=[ids_1;ids_remaining(i)];
%                ids_all=[ids_all;ids_remaining(i)];
%                preds_final=[preds_final,0];
%            else
%                if b(i)==2
%                    ids_23=[ids_23;ids_remaining(i)];
%                    ids_all=[ids_all;ids_remaining(i)];
%                    preds_final=[preds_final,1];
%                else
%                    if b(i)==3
%                        ids_4=[ids_4;ids_remaining(i)];
%                        ids_all=[ids_all;ids_remaining(i)];
%                        preds_final=[preds_final,2];
%                    else
%                        if b(i)==4
%                            ids_5=[ids_5;ids_remaining(i)];
%                            ids_all=[ids_all;ids_remaining(i)];
%                            preds_final=[preds_final,3];
%                        else
%                            ids_6=[ids_6;ids_remaining(i)];
%                            ids_all=[ids_all;ids_remaining(i)];
%                            preds_final=[preds_final,4];
%                        end
%                    end
%                end
%            end
%        end
%        
%        probs_1=sum(probs_clean(ids_all,layer_1),2);
%        probs_23=sum(probs_clean(ids_all,layer_23),2);
%        probs_4=sum(probs_clean(ids_all,layer_4),2);
%        probs_5=sum(probs_clean(ids_all,layer_5),2);
%        probs_6=sum(probs_clean(ids_all,layer_6),2);
      % probs_clusters=[probs_1,probs_23,probs_4,probs_5,probs_6];
       
       
      
    time_elapsed=toc;
    disp(strcat('CLUSTER MERGING TO LAYERS DONE in : ',num2str(time_elapsed),' seconds'));

%     %% EXTRAPOLATION
%     
%     all_x=classification_table.centroid_x(classification_table.NeuN==1);
%     all_y=classification_table.centroid_y(classification_table.NeuN==1);
%     
%     [nns,dist]=knnsearch(call(:,ids_all)',([all_x,all_y]),'K',11);
%     
%     
%     %in a neighborhood window of 500x500
%     dist_thresh=1000;
%     preds=[];
%     probs=[];
%     ids=[];
%     for i=1:size(all_x)
%         nn_valid=nns(i,dist(i,:)<dist_thresh);
%         if ~isempty(nn_valid)
%             [a,~]=max(preds_final(nn_valid));
%             %all probs
%             preds=[preds,a];
%             ids=[ids,i];
%             if ~isempty(layer_1)
%                 prob_1=sum(mean(probs_clean(nn_valid,layer_1)),2);
%             else
%                 prob_1=0;
%             end
%             if ~isempty(layer_23)
%                 prob_23=sum(mean(probs_clean(nn_valid,layer_23)),2);
%             else
%                 prob_23=0;
%             end
%             if ~isempty(layer_4)
%                 prob_4=sum(mean(probs_clean(nn_valid,layer_4)),2);
%             else
%                 prob_4=0;
%             end
%             if ~isempty(layer_5)
%                 prob_5=sum(mean(probs_clean(nn_valid,layer_5)),2);
%             else
%                 prob_5=0;
%             end
%             if ~isempty(layer_6)
%                 prob_6=sum(mean(probs_clean(nn_valid,layer_6)),2);
%             else 
%                 prob_6=0;
%             end
%             prob_i=[prob_1,prob_23,prob_4,prob_5,prob_6];
%             probs=[probs;prob_i/sum(prob_i)];
%         end
%     end
%     
%     probs_1=sum(probs_clean(ids_all,layer_1),2);
%     probs_23=sum(probs_clean(ids_all,layer_23),2);
%     probs_4=sum(probs_clean(ids_all,layer_4),2);
%     probs_5=sum(probs_clean(ids_all,layer_5),2);
%     probs_6=sum(probs_clean(ids_all,layer_6),2);
%     probs_clusters=[probs_1,probs_23,probs_4,probs_5,probs_6];
%     
%     ids_1_nn=ids(preds==0);
%     ids_23_nn=ids(preds==1);
%     ids_4_nn=ids(preds==2);
%     ids_5_nn=ids(preds==3);
%     ids_6_nn=ids(preds==4);
%     
%     clf;
%     width=1500;
%     height=1000;
%     set(gcf,'position',[1,1,width,height])
%     imshow(im1);
%     hold on;
%     h1=plot(all_x(ids_1_nn),all_y(ids_1_nn),'o','Color','c','MarkerSize',2);
%     %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
%     set(h1, 'markerfacecolor', get(h1, 'color'));
%     hold on;
%     h23=plot(all_x(ids_23_nn),all_y(ids_23_nn),'o','Color','r','MarkerSize',2);
%     %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
%     set(h23, 'markerfacecolor', get(h23, 'color'));
%     hold on;
%     h4=plot(all_x(ids_4_nn),all_y(ids_4_nn),'o','Color','g','MarkerSize',2);
%     %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
%     set(h4, 'markerfacecolor', get(h4, 'color'));
%     hold on;
%     h5=plot(all_x(ids_5_nn),all_y(ids_5_nn),'o','Color','y','MarkerSize',2);
%     %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
%     set(h5, 'markerfacecolor', get(h5, 'color'));
%     hold on;
%     h6=plot(all_x(ids_6_nn),all_y(ids_6_nn),'o','Color','b','MarkerSize',2);
%     %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
%     set(h6, 'markerfacecolor', get(h6, 'color')); 
%     saveas(gcf,fullfile(output_folder,strcat('merged_layers_full.png')));
%     
    % NEED TO UPDATE
    %uncertainty_maps(im1, call, probs_clean,preds_clean,layer_1,layer_23,layer_4,layer_5,layer_6, fullfile(output_folder,'uncertainty_maps'), 'full');
    %uncertainty_maps(im1, call, probs_clean,preds_clean,layer_1,layer_23,layer_4,layer_5,layer_6, fullfile(output_folder,'uncertainty_maps'), 'layer');

    thresh_vals=uncertainty_maps_new(im1, call(:,ids_all), probs_all_nr,layers_final, fullfile(output_folder,'uncertainty_maps'), 'layer');
    save_high_prob_hulls_new(call(:,ids_all),layers_final,probs_all_nr, fullfile(output_folder,'hulls'),im1,thresh_vals);
    boundary_maps_new(im1, call, probs_clean,preds_clean,layer_23, layer_4,layer_5,layer_6, fullfile(output_folder,'uncertainty_maps'));
   
    
    %uncertainty_maps(im1,[all_x(ids),all_y(ids)]',probs,preds,layer_1,layer_23,layer_4,layer_5,layer_6,fullfile(output_folder,'uncertainity_maps'),'layer');
    
    %uncertainty_maps(im1, call, probs_clean,preds_clean,layer_1,layer_23,layer_4,layer_5,layer_6, fullfile(output_folder,'uncertainty_maps'), 'layer');
    
   
end

