function selected_ids = get_cluster_prob_scores(preds,dpmm_results,centroids,iter,output_folder,cluster_ids_selected,lbl, plotColors)
%now renumbered as per ids_remaining
%addpath(genpath('subplot_tight/'));
if ~exist(fullfile(output_folder,'iterations'), 'dir')
    mkdir(fullfile(output_folder,'iterations'))
end
[N,~]=size(dpmm_results.q_of_z);
cluster_centers=dpmm_results.hp_posterior.m;

N=0;


% ML_map=map_constraints(ML);
% CL_map=map_constraints(CL);

%number of points to draw
M=100;

close all;
%trying
m=N;

selected_ids=[];
plot_cnt=1;
sq=ceil(sqrt(length(cluster_ids_selected)));
c=ceil(length(cluster_ids_selected)/sq);
r=ceil(length(cluster_ids_selected)/c);

clf;
for i=1:length(cluster_ids_selected)
    N=size(preds(preds==cluster_ids_selected(i)),1);
    m=min(sqrt(N),M);
    m=N;
    %for cluster i, find all points in it and get their border scores
    cluster_ids=find(preds==cluster_ids_selected(i));
    num_pts_select=max(floor(m*length(cluster_ids)/N),2);%atleast 2 points are selected
    y = randsample(length(cluster_ids),num_pts_select);
    selected_ids{i}=cluster_ids(y);
    
    if ~isempty(y)
        subplot_tight(r,c,plot_cnt);
        scatter(centroids(1,cluster_ids),centroids(2,cluster_ids),[],plotColors(cluster_ids_selected(i),:));
        %hold on;
        %scatter(centroids(1,cluster_ids(y)),centroids(2,cluster_ids(y)),'k*');
        xlim([0 43054]); %for S1
        ylim([0 29398]);
        set(gca,'xtick',[]);
        set(gca,'ytick',[]);
        set(gca,'xdir','reverse','ydir','reverse');
        %axis off ; 
        title(['Cluster ',num2str(cluster_ids_selected(i))]);
        plot_cnt=plot_cnt+1;
    end
    saveas(gcf,fullfile(output_folder,'iterations',strcat('border_score_split_merge_iter_',lbl,'_',num2str(iter),'_',num2str(i),'.png')));

end
   
% clf;
% scatter(centroids(1,:),centroids(2,:),[],preds);
% colormap(jet);
% colorbar;
% title([num2str(length(unique(preds))),'Clusters found']);
% hold on;
% if ~isempty(selected_ids)
%     scatter(centroids(1,selected_ids),centroids(2,selected_ids),'k*');
%     hold on;
% end
%

    end

