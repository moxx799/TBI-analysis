function [split_clusters, merge_clusters]=clusters_to_split_merge(preds_clean,call,plotColors,im1,output_folder);
    %show all clusters
    unique_preds=unique(preds_clean);
   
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
    split_flag='N';
    split_flag=input('Do you want to split any clusters (Enter Y or N)','s');
    if split_flag =='y' || split_flag=='Y'
        split_clusters=input('Enter array of clusters to be split');
    else
        split_clusters=[];
    end
    
    merge_flag='N';
    merge_flag=input('Do you want to merge any clusters (Enter Y or N)','s');
    if merge_flag =='y' || merge_flag=='Y'
         merge_clusters=input('Enter array of cluster pairs to be merged');
    else
         merge_clusters=[];
    end
   
end


