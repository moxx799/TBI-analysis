function [split_clusters, keep_clusters]=clusters_based_actions(preds_clean,call,plotColors,im1,output_folder,keep_cluster_ids,classification_table)
    %show extended clusters
    split_clusters=[];
    keep_clusters=[];
    iter=0;
    
    while isempty(split_clusters) && isempty(keep_clusters)
        iter=iter+1;
        if iter>2
            disp('In order to continue clustering, either keep or split clusters');
        end
        disp('Keep or split clusters');
        unique_preds=unique(preds_clean);

        kept_ids=[];
        for i=1:numel(keep_cluster_ids)
            if ~isempty(keep_cluster_ids{i})
                kept_ids=[kept_ids;i];
            end
        end

        unique_preds_new=setdiff(unique_preds,kept_ids);

        k=ceil(sqrt(length(unique_preds_new)));
        c=ceil(length(unique_preds_new)/k);
        r=ceil(length(unique_preds_new)/c);
        plotcnt=1;
        clf;
        for i=1:length(unique_preds_new)
            subplot_tight(c,r,plotcnt);
            imshow(im1);
            hold on
            call_i=call(:,preds_clean==unique_preds_new(i));
            h1=plot(call_i(1,:),call_i(2,:),'o','Color',plotColors(unique_preds_new(i),:),'MarkerSize',2);
            %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
            set(h1, 'markerfacecolor', get(h1, 'color'));
            title(['Cluster ',num2str(unique_preds_new(i))]);
            plotcnt=plotcnt+1;
        end

        keep_flag=input('Do you want to keep any clusters (Enter Y or N)','s');
        if keep_flag =='y' || keep_flag=='Y'
             ids=[];
             for i=1:numel(keep_cluster_ids)
                 if ~isempty(keep_cluster_ids{i})
                     ids=[ids,i];
                 end
             end
             disp(strcat('Current clusters saved: ',num2str(ids)))
             keep_clusters=input('Enter array of cluster ids to be kept');
        else
             keep_clusters=[];
        end

        split_flag=input('Do you want to split any clusters (Enter Y or N)','s');
        if split_flag =='y' || split_flag=='Y'
            split_clusters=input('Enter array of cluster ids to be split');
        else
            split_clusters=[];
        end

    end
end


