function [layers_1,layers_23,layers_4,layers_5,layers_6a,layers_6b,cluster_scores]=cluster_evaluation_v4(cortical_depth, probs_clean, preds_clean, call,plotColors,im1,output_folder,iter, eval_mode,prev_layers_1,prev_layers_23,prev_layers_4,prev_layers_5,prev_layers_6a,prev_layers_6b)
    %show extended clusters
    disp('Beginning Layer Quality Evaluation');
    
    unique_preds=unique(preds_clean);
    merging_done='n';
    while merging_done=='n' || merging_done=='N'
        close all;
        %% show clusters
        k=ceil(sqrt(length(unique_preds)));
        c=ceil(length(unique_preds)/k);
        r=ceil(length(unique_preds)/c);
        plotcnt=1;
        clf;
        for i=1:length(unique_preds)
            if unique_preds(i)~=0
                subplot_tight(c,r,plotcnt);
                imshow(im1);
                hold on
                call_i=call(:,preds_clean==unique_preds(i));
                h1=plot(call_i(1,:),call_i(2,:),'o','Color',plotColors(unique_preds(i),:),'MarkerSize',2);
                %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
                set(h1, 'markerfacecolor', get(h1, 'color'));
                title(['Cluster ',num2str(unique_preds(i))]);
                plotcnt=plotcnt+1;
            end
        end
        set(gcf,'units','normalized','outerposition',[0 0 1 1]);

       %% merge clusters to layers
       prev_layer_1=[];
       if ~isempty(prev_layer_1)
           disp(strcat('Current Layer 1 cluster ids: ')) 
           disp(layers_1);
       end
       layer_1=input('Enter additional array of cluster ids for layer 1');
       
       if ~isempty(prev_layers_23)
           disp(strcat('Current Layer 2+3 cluster ids: ')) 
           disp(prev_layers_23);
       end
       layer_23=input('Enter additional array of cluster ids for layer 2+3');
       
       if ~isempty(prev_layers_4)
           disp(strcat('Current Layer 4 cluster ids: ')) 
           disp(prev_layers_4);
       end
       layer_4=input('Enter additional array of cluster ids for layer 4');
       
       if ~isempty(prev_layers_5)
           disp(strcat('Current Layer 5 cluster ids: ')) 
           disp(prev_layers_5);
       end
       layer_5=input('Enter additional array of cluster ids for layer 5');
       
       if ~isempty(prev_layers_6a)
           disp(strcat('Current Layer 6a cluster ids: ')) 
           disp(prev_layers_6a);
       end
       layer_6a=input('Enter additional array of cluster ids for layer 6a');

       if ~isempty(prev_layers_6b)
           disp(strcat('Current Layer 6b cluster ids: ')) 
           disp(prev_layers_6b);
       end
       layer_6b=input('Enter additional array of cluster ids for layer 6b');
       
       layers_1=[prev_layers_1;layer_1];
       layers_23=[prev_layers_23,layer_23];
       layers_4=[prev_layers_4,layer_4];
       layers_5=[prev_layers_5,layer_5];
       layers_6a=[prev_layers_6a,layer_6a];
       layers_6b=[prev_layers_6b,layer_6b];
       
       %preds final : 0-> Layer 1, 1-> Layer 2+3, 2-> Layer 4, 3-> Layer 5, 4-> Layer 6a, 5->Layer 6b 
       %% save the final layers
       ids_1=[];
       ids_23=[];
       ids_4=[];
       ids_5=[];
       ids_6a=[];
       ids_6b=[];
       
       layers_final=[];  % final predictions (layer labels, 0 to 4
       clusters_final=[];
       ids_all=[];
       
       len=0;
       for i=1:size(layers_1,2)
           ids_1=[ids_1;find(preds_clean==layers_1(i))];
           len=len+size(find(preds_clean==layers_1(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layers_1(i))];
       end
       layers_final=[layers_final,0*ones(1,len)];
       
       len=0;
       for i=1:size(layers_23,2)
           ids_23=[ids_23;find(preds_clean==layers_23(i))];
           len=len+size(find(preds_clean==layers_23(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layers_23(i))];
       end
       layers_final=[layers_final,1*ones(1,len)];
       
       len=0;
       for i=1:size(layers_4,2)
           ids_4=[ids_4;find(preds_clean==layers_4(i))];
           len=len+size(find(preds_clean==layers_4(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layers_4(i))];
       end
       layers_final=[layers_final,2*ones(1,len)];
       
       len=0;
       for i=1:size(layers_5,2)
           ids_5=[ids_5;find(preds_clean==layers_5(i))];
           len=len+size(find(preds_clean==layers_5(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layers_5(i))];
       end
       layers_final=[layers_final,3*ones(1,len)];
       
       len=0;
       for i=1:size(layers_6a,2)
           ids_6a=[ids_6a;find(preds_clean==layers_6a(i))];
           len=len+size(find(preds_clean==layers_6a(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layers_6a(i))];
       end
       layers_final=[layers_final,4*ones(1,len)];
       
       len=0;
       for i=1:size(layers_6b,2)
           ids_6b=[ids_6b;find(preds_clean==layers_6b(i))];
           len=len+size(find(preds_clean==layers_6b(i)),1);
           clusters_final=[clusters_final;preds_clean(preds_clean==layers_6b(i))];
       end
       layers_final=[layers_final,5*ones(1,len)];
       
       ids_all=[ids_1;ids_23;ids_4;ids_5;ids_6a;ids_6b];
       
       clf; 
        subplot_tight(2,3,1);
        imshow(im1);
        hold on;
        h1=plot(call(1,ids_1),call(2,ids_1),'o','Color','c','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h1, 'markerfacecolor', get(h1, 'color'));
        title('Layer 1');
        
        clf; 
        subplot_tight(2,3,2);
        imshow(im1);
        hold on;
        h23=plot(call(1,ids_23),call(2,ids_23),'o','Color','r','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h23, 'markerfacecolor', get(h23, 'color'));
        title('Layer 2+3');
        
        subplot_tight(2,3,3);
        imshow(im1);
        hold on;
        h4=plot(call(1,ids_4),call(2,ids_4),'o','Color','g','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h4, 'markerfacecolor', get(h4, 'color'));
        title('Layer 4');
        
        subplot_tight(2,3,4);
        imshow(im1);
        hold on;
        h5=plot(call(1,ids_5),call(2,ids_5),'o','Color','y','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h5, 'markerfacecolor', get(h5, 'color'));
        title('Layer 5');
        
        subplot_tight(2,3,5);
        imshow(im1);
        hold on;
        h6a=plot(call(1,ids_6a),call(2,ids_6a),'o','Color','b','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h6a, 'markerfacecolor', get(h6a, 'color'));
        title('Layer 6a');
        
        subplot_tight(2,3,6);
        imshow(im1);
        hold on;
        h6b=plot(call(1,ids_6b),call(2,ids_6b),'o','Color','m','MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h6b, 'markerfacecolor', get(h6b, 'color'));
        title('Layer 6b');
       
        merging_done=input('Is merging done? (Enter y/n)','s');
        
    end
   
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
    h6a=plot(call(1,ids_6),call(2,ids_6),'o','Color','b','MarkerSize',2);
    %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
    hold on;
    set(h6a, 'markerfacecolor', get(h6a, 'color'));
    h6b=plot(call(1,ids_6b),call(2,ids_6b),'o','Color','m','MarkerSize',2);
    %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
    set(h6b, 'markerfacecolor', get(h6b, 'color'));
    saveas(gcf,fullfile(output_folder,strcat('merged_layers_',num2str(iter),'.png')));

    if eval_mode==1
        mask_path=fullfile('C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\masks');

        im_l_1=imread(fullfile(mask_path,'L-CX-S1BF-LAYER-1_new.png'));
        im_r_1=imread(fullfile(mask_path,'R-CX-S1BF-LAYER-1_new.png'));
        
        im_l_23=imread(fullfile(mask_path,'L-CX-S1BF-LAYER-2_3_new.png'));
        im_r_23=imread(fullfile(mask_path,'R-CX-S1BF-LAYER-2_3_new.png'));

        im_l_4=imread(fullfile(mask_path,'L-CX-S1BF-LAYER-4_new.png'));
        im_r_4=imread(fullfile(mask_path,'R-CX-S1BF-LAYER-4_new.png'));

        im_l_5=imread(fullfile(mask_path,'L-CX-S1BF-LAYER-5_new.png'));
        im_r_5=imread(fullfile(mask_path,'R-CX-S1BF-LAYER-5_new.png'));

        im_l_6a=imread(fullfile(mask_path,'L-CX-S1BF-LAYER-6A_new.png'));
        im_r_6a=imread(fullfile(mask_path,'R-CX-S1BF-LAYER-6A_new.png'));

        im_l_6b=imread(fullfile(mask_path,'L-CX-S1BF-LAYER-6B_new.png'));
        im_r_6b=imread(fullfile(mask_path,'R-CX-S1BF-LAYER-6B_new.png'));

        mask_1 = im_l_1 +im_r_1;
        mask_23= im_l_23+ im_r_23;
        mask_4 = im_l_4 + im_r_4;
        mask_5 = im_l_5 + im_r_5;
        mask_6a = im_l_6a + im_r_6a;
        mask_6b = im_l_6b + im_r_6b;
        
        clear im_l_1;
        clear im_r_1;
        
        clear im_l_23;
        clear im_r_23;

        clear im_l_4;
        clear im_r_4;

        clear im_l_5;
        clear im_r_5;

        clear im_l_6a;
        clear im_r_6a;

        clear im_l_6b;
        clear im_r_6b;
        
        % for layer_1
        [num_1_pos,num_1_neg] = detection_counts(call,ids_1,mask_1,mask_23+mask_4+mask_5+mask_6a+mask_6b);
        
         % for layer_23
        [num_23_pos,num_23_neg] = detection_counts(call,ids_23,mask_23,mask_1+mask_4+mask_5+mask_6a+mask_6b);
 
        % for layer_4
        [num_4_pos,num_4_neg] = detection_counts(call,ids_4,mask_4,mask_23+mask_1+mask_5+mask_6a+mask_6b);

       % for layer_5
        [num_5_pos,num_5_neg] = detection_counts(call,ids_5,mask_5,mask_23+mask_4+mask_1+mask_6a+mask_6b);

        % for layer_6a
        [num_6a_pos,num_6a_neg] = detection_counts(call,ids_6a,mask_6a,mask_23+mask_4+mask_5+mask_1+mask_6b);
        
        % for layer_6b
        [num_6b_pos,num_6b_neg] = detection_counts(call,ids_6b,mask_6b,mask_23+mask_4+mask_5+mask_6a+mask_1);
        
       cluster_scores=[num_1_pos/(num_1_pos+num_1_neg) num_23_pos/(num_23_pos+num_23_neg) num_4_pos/(num_4_pos+num_4_neg) num_5_pos/(num_5_pos+num_5_neg) num_6a_pos/(num_6a_pos+num_6a_neg) num_6b_pos/(num_6b_pos+num_6b_neg)];
       
%        count_total=0;
%        for j=1:size(call,2)
%            cx=call(1,j);
%            cy=call(2,j);
%            if mask_23(cy,cx)>0 || mask_4(cy,cx)>0 || mask_5(cy,cx)>0 || mask_6(cy,cx)>0
%                 count_total=count_total+1;
%            end
%        end
%        
%        % total not in nature, because higher score if more points are
%        % detected fraction in the S1bF region
%        frac_predicted=(num_23_neg+num_23_pos+num_4_neg+num_4_pos+num_5_neg+num_5_pos+num_6_neg+num_6_pos)/count_total;
       frac_predicted=size(ids_all,1)/size(call,2);
       cluster_scores=cluster_scores*frac_predicted;
    else
        cluster_scores=[0 0 0 0 0 0];
    end
    
    %% UNCERTAINTY MAPS
    %extend
    ids_left=setdiff(1:size(call,2),ids_all);

%     centroids_full_new=[];
%     labels_full_new=[];
%     for i=1:length(ids_left)
%         [nn,d_nn]=knnsearch(call(:,ids_all)',call(:,ids_left(i))','K',21);
%         %remove self
%         nn=nn(2:end);
%         d_nn=d_nn(2:end);
%         cortical_depth_nn=cortical_depth(ids_all(nn));
%         cortical_depth_query=cortical_depth(ids_left(i));
%         nn_filtered=nn(abs(cortical_depth_nn-cortical_depth_query)<=250);
%         preds_nn=preds_clean(ids_all(nn_filtered));
%         preds_nn_new=zeros(size(preds_nn));
%         for j=1:size(layers_1,2)
%             preds_nn_new(preds_nn==layers_1(j))=1;
%         end
%         for j=1:size(layers_23,2)
%             preds_nn_new(preds_nn==layers_23(j))=2;
%         end
%         for j=1:size(layers_4,2)
%             preds_nn_new(preds_nn==layers_4(j))=3;
%         end
%         for j=1:size(layers_5,2)
%             preds_nn_new(preds_nn==layers_5(j))=4;
%             end
%         for j=1:size(layers_6,2)
%             preds_nn_new(preds_nn==layers_6(j))=5;
%             end
%         preds_nn_filter=preds_nn_new(preds_nn_new~=0);
%         n=histc(preds_nn_filter,1:5);
%         [yy,ii]= sort(n,'descend');
%         if ~isempty(preds_nn_filter)
%             if ii(1)~=0
%                 centroids_full_new=[centroids_full_new;call(:,ids_left(i))];
%                 labels_full_new=[labels_full_new;ii(1)];
% %                 if ii(1)==1
% %                     ids_23=[ids_23;ids_left(i)];
% %                 else if ii(1)==2
% %                         ids_4=[ids_4;ids_left(i)];
% %                     else if ii(1)==3
% %                             ids_5=[ids_5;ids_left(i)];
% %                         else
% %                             ids_6=[ids_6;ids_left(i)];
% %                         end
% %                     end
% %                 end
%             end
%         end 
%     end

    
       probs_1=zeros(size(clusters_final,1),1);
       probs_23=zeros(size(clusters_final,1),1);
       probs_4=zeros(size(clusters_final,1),1);
       probs_5=zeros(size(clusters_final,1),1);
       probs_6=zeros(size(clusters_final,1),1);
       
       if ~isempty(layers_1)
           [a,~]=max(probs_clean(ids_all,layers_1),[],2);
           probs_1=a;
       end
       
       if ~isempty(layers_23)
           [a,~]=max(probs_clean(ids_all,layers_23),[],2);
           probs_23=a;
       end
       
       if ~isempty(layers_4)
           [a,~]=max(probs_clean(ids_all,layers_4),[],2);
            probs_4=a;
       end
       
       if ~isempty(layers_5)
            [a,~]=max(probs_clean(ids_all,layers_5),[],2);
            probs_5=a;
       end

       if ~isempty(layers_6)
            [a,~]=max(probs_clean(ids_all,layers_6),[],2);
            probs_6=a;
       end
       
       probs_all=[probs_1,probs_23,probs_4,probs_5,probs_6];
       sum_probs=sum(probs_all,2);
       
       probs_all_nr=probs_all./sum_probs;
       
     thresh_vals=uncertainty_maps_new(im1, call(:,ids_all), probs_all_nr,layers_final, fullfile(output_folder,'uncertainty_maps'), strcat('iter_',num2str(iter)));
     boundary_maps_new(im1, call, probs_clean,preds_clean,layers_23, layers_4,layers_5,layers_6, fullfile(output_folder,'uncertainty_maps'),iter);
   
end


