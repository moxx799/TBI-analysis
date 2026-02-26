function boundary_maps_new(im1, call, probs_clean,preds_clean,layer_23, layer_4,layer_5,layer_6,output_folder,iter)
  
tic
   if ~exist(output_folder, 'dir')
       mkdir(output_folder)
    end
    if nargin<10
       postfix='final';
    else
        postfix=num2str(iter);
    end
   %mode: layer (operates on a layer) or full (operates on whole cortex)
   YlOrRd=cbrewer('seq', 'YlOrRd', 10);
   colors = colormap(YlOrRd);

   %%% LAYER 23 %%%%
   
    if ~isempty(layer_23)
        clf;
        imshow(im1);

        for i=1:size(layer_23,2)
            %access each cluster
            ids_cluster=find(preds_clean==layer_23(i));
            probs_cluster=probs_clean(ids_cluster,:);
            %find neighboring for each
            [~,ii]=sort(probs_cluster,2);
            if size(ii,2)>1
                lbl_neighbor=ii(:,end-1);
            else
                lbl_neighbor=ii(:,1);
            end
            probs_neighbor=[];
            for j=1:size(ids_cluster)
                probs_neighbor=[probs_neighbor;probs_cluster(j,lbl_neighbor(j))];
            end
            hold on;
            scatter(call(1,ids_cluster),call(2,ids_cluster),2,probs_neighbor);
        end
        colormap(YlOrRd);
        h=colorbar;set(h,'ylim',[0.0,0.5]);
        caxis([0.0,0.5]);

        saveas(gcf,fullfile(output_folder,strcat('layer_23_boundary_map_',postfix,'.png')));
    end
     %%% LAYER 4 %%%%
   
    if ~isempty(layer_4)
        clf;
        imshow(im1);

        for i=1:size(layer_4,2)
            %access each cluster
            ids_cluster=find(preds_clean==layer_4(i));
            probs_cluster=probs_clean(ids_cluster,:);
            %find neighboring for each
            [~,ii]=sort(probs_cluster,2);
            if size(ii,2)>1
                lbl_neighbor=ii(:,end-1);
            else
                lbl_neighbor=ii(:,1);
            end
            probs_neighbor=[];
            for j=1:size(ids_cluster)
                probs_neighbor=[probs_neighbor;probs_cluster(j,lbl_neighbor(j))];
            end
            hold on;
            scatter(call(1,ids_cluster),call(2,ids_cluster),2,probs_neighbor);
        end
        colormap(YlOrRd);
        h=colorbar;set(h,'ylim',[0.0,0.5]);
        caxis([0.0,0.5]);

        saveas(gcf,fullfile(output_folder,strcat('layer_4_boundary_map_',postfix,'.png')));
    end
     %%% LAYER 5 %%%%
   
    if ~isempty(layer_5)
        clf;
        imshow(im1);

        for i=1:size(layer_5,2)
            %access each cluster
            ids_cluster=find(preds_clean==layer_5(i));
            probs_cluster=probs_clean(ids_cluster,:);
            %find neighboring for each
            [~,ii]=sort(probs_cluster,2);
            if size(ii,2)>1
                lbl_neighbor=ii(:,end-1);
            else
                lbl_neighbor=ii(:,1);
            end
            probs_neighbor=[];
            for j=1:size(ids_cluster)
                probs_neighbor=[probs_neighbor;probs_cluster(j,lbl_neighbor(j))];
            end
            hold on;
            scatter(call(1,ids_cluster),call(2,ids_cluster),2,probs_neighbor);
        end
        colormap(YlOrRd);
        h=colorbar;set(h,'ylim',[0.0,0.5]);
        caxis([0.0,0.5]);

        saveas(gcf,fullfile(output_folder,strcat('layer_5_boundary_map_',postfix,'.png')));
    end
     %%% LAYER 6 %%%%
   
    if ~isempty(layer_6)
        clf;
        imshow(im1);

        for i=1:size(layer_6,2)
            %access each cluster
            ids_cluster=find(preds_clean==layer_6(i));
            probs_cluster=probs_clean(ids_cluster,:);
            %find neighboring for each
            [~,ii]=sort(probs_cluster,2);
            if size(ii,2)>1
                lbl_neighbor=ii(:,end-1);
            else
                lbl_neighbor=ii(:,1);
            end
            probs_neighbor=[];
            for j=1:size(ids_cluster)
                probs_neighbor=[probs_neighbor;probs_cluster(j,lbl_neighbor(j))];
            end
            hold on;
            scatter(call(1,ids_cluster),call(2,ids_cluster),2,probs_neighbor);
        end
        colormap(YlOrRd);
        h=colorbar;set(h,'ylim',[0.0,0.5]);
        caxis([0.0,0.5]);

        saveas(gcf,fullfile(output_folder,strcat('layer_6_boundary_map_',postfix,'.png')));
    end
    %% Separately boundary mapping
    if ~isempty(layer_23)
        for i=1:size(layer_23,2)
            clf;
            imshow(im1);
            %access each cluster
            ids_cluster=find(preds_clean==layer_23(i));
            probs_cluster=probs_clean(ids_cluster,:);
            %find neighboring for each
            [~,ii]=sort(probs_cluster,2);
            if size(ii,2)>1
                lbl_neighbor=ii(:,end-1);
            else
                lbl_neighbor=ii(:,1);
            end
            probs_neighbor=[];
            for j=1:size(ids_cluster)
                probs_neighbor=[probs_neighbor;probs_cluster(j,lbl_neighbor(j))];
            end
            hold on;
            scatter(call(1,ids_cluster),call(2,ids_cluster),2,probs_neighbor);
            colormap(YlOrRd);
            h=colorbar;set(h,'ylim',[0.0,0.5]);
            caxis([0.0,0.5]);
            saveas(gcf,fullfile(output_folder,strcat('layer_23_cluster_',num2str(layer_23(i)),'_boundary_map_',postfix,'.png')));
        end
    end
       
    if ~isempty(layer_4)
        for i=1:size(layer_4,2)
            clf;
            imshow(im1);
            %access each cluster
            ids_cluster=find(preds_clean==layer_4(i));
            probs_cluster=probs_clean(ids_cluster,:);
            %find neighboring for each
            [~,ii]=sort(probs_cluster,2);
            if size(ii,2)>1
                lbl_neighbor=ii(:,end-1);
            else
                lbl_neighbor=ii(:,1);
            end
            probs_neighbor=[];
            for j=1:size(ids_cluster)
                probs_neighbor=[probs_neighbor;probs_cluster(j,lbl_neighbor(j))];
            end
            hold on;
            scatter(call(1,ids_cluster),call(2,ids_cluster),2,probs_neighbor);
            colormap(YlOrRd);
            h=colorbar;set(h,'ylim',[0.0,0.5]);
            caxis([0.0,0.5]);
            saveas(gcf,fullfile(output_folder,strcat('layer_4_cluster_',num2str(layer_4(i)),'_boundary_map_',postfix,'.png')));
        end
    end
    
    if ~isempty(layer_5)
        for i=1:size(layer_5,2)
            clf;
            imshow(im1);
            %access each cluster
            ids_cluster=find(preds_clean==layer_5(i));
            probs_cluster=probs_clean(ids_cluster,:);
            %find neighboring for each
            [~,ii]=sort(probs_cluster,2);
            if size(ii,2)>1
                lbl_neighbor=ii(:,end-1);
            else
                lbl_neighbor=ii(:,1);
            end
            probs_neighbor=[];
            for j=1:size(ids_cluster)
                probs_neighbor=[probs_neighbor;probs_cluster(j,lbl_neighbor(j))];
            end
            hold on;
            scatter(call(1,ids_cluster),call(2,ids_cluster),2,probs_neighbor);
            colormap(YlOrRd);
            h=colorbar;set(h,'ylim',[0.0,0.5]);
            caxis([0.0,0.5]);
            saveas(gcf,fullfile(output_folder,strcat('layer_5_cluster_',num2str(layer_5(i)),'_boundary_map_',postfix,'.png')));
        end
    end
      
    if ~isempty(layer_6)
        for i=1:size(layer_6,2)
            clf;
            imshow(im1);
            %access each cluster
            ids_cluster=find(preds_clean==layer_6(i));
            probs_cluster=probs_clean(ids_cluster,:);
            %find neighboring for each
            [~,ii]=sort(probs_cluster,2);
            if size(ii,2)>1
                lbl_neighbor=ii(:,end-1);
            else
                lbl_neighbor=ii(:,1);
            end
            probs_neighbor=[];
            for j=1:size(ids_cluster)
                probs_neighbor=[probs_neighbor;probs_cluster(j,lbl_neighbor(j))];
            end
            hold on;
            scatter(call(1,ids_cluster),call(2,ids_cluster),2,probs_neighbor);
            colormap(YlOrRd);
            h=colorbar;set(h,'ylim',[0.0,0.5]);
            caxis([0.0,0.5]);
            saveas(gcf,fullfile(output_folder,strcat('layer_6_cluster_',num2str(layer_6(i)),'_boundary_map_',postfix,'.png')));
        end
    end
    
   time_elapsed=toc;
   disp(strcat('BOUNDARY MAPS CREATED in : ',num2str(time_elapsed),' seconds'));
end

