function [prev_preds, prev_probs] = save_clustering_results(preds_clean,probs_clean, call,iter,plotColors,im1,output_folder,classification_table)
    unique_preds=unique(preds_clean);
    width=1500;
    height=1000;
    %clf;
    figure;
    set(gcf,'position',[1,1,width,height])
    imshow(im1);
    hold on;
    for j=1:length(unique_preds)
        %j, unique_preds(j)
        call_j=call(:,preds_clean==unique_preds(j));
        h1=plot(call_j(1,:),call_j(2,:),'o','Color',plotColors(unique_preds(j),:),'MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h1, 'markerfacecolor', get(h1, 'color'));
        hold on;
    end

    prev_preds=preds_clean;
    prev_probs=probs_clean;
    
    num_cluster=length(unique(preds_clean));
    
    title([num2str(num_cluster),'Clusters found']);
    saveas(gcf,fullfile(output_folder,'iterations',strcat('all_clusters_iter_',num2str(iter),'.png')));
    writeNPY(preds_clean,fullfile(output_folder,'iterations',strcat('preds_iter_',num2str(iter),'.npy')));
    writeNPY(probs_clean,fullfile(output_folder,'iterations',strcat('probs_iter_',num2str(iter),'.npy')));
 
    figure;
   
    k=ceil(sqrt(length(unique_preds)));
    c=ceil(length(unique_preds)/k);
    r=ceil(length(unique_preds)/c);
    %overwriting for same sized plots
    %c=3;
    %r=4;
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
    saveas(gcf,fullfile(output_folder,'iterations',strcat('all_clusters_sep_iter_',num2str(iter),'.png')));
    
end

