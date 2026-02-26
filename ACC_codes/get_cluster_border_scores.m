function selected_ids = get_cluster_border_scores(preds,probs,dpmm_results,features,centroids,ML,CL,iter,output_folder,cluster_ids_selected)
addpath(genpath('subplot_tight/'));
[N,~]=size(dpmm_results.q_of_z);
cluster_centers=dpmm_results.hp_posterior.m;

% ML_map=map_constraints(ML);
% CL_map=map_constraints(CL);

%number of points to draw
M=100;
m=min(sqrt(N),M);

selected_ids=[];
plot_cnt=1;
sq=ceil(sqrt(length(cluster_ids_selected)));
c=ceil(length(cluster_ids_selected)/sq);
r=ceil(length(cluster_ids_selected)/c);

clf;
for i=1:length(cluster_ids_selected)
    %for cluster i, find all points in it and get their border scores
    cluster_ids=find(preds==cluster_ids_selected(i));
    for j=1:length(cluster_ids)
        a=features(:,cluster_ids(j));
        probs_a=probs(cluster_ids(j),:);
        [~,idx]=sort(probs_a);
        cl=idx(end);
        cl_nn=idx(end-1);
        ml_a=0;
        cl_a=0;
        if ismember(cluster_ids(j),[ML{:}])%isKey(ML_map,num2str(cluster_ids(j)))
            k=1;
            while (ml_a==0 && k<numel(ML)) 
                if ismember(cluster_ids(j),ML{k})
                    ml_a=length(ML{k})-1;
                end
                k=k+1;
            end
        end
%         if isKey(CL_map,num2str(cluster_ids(j)))
%             cl_a=length(CL_map(num2str(cluster_ids(j))));
%         end
        if ismember(cluster_ids(j),[CL{:}])%isKey(ML_map,num2str(cluster_ids(j)))
            k=1;
            while (cl_a==0 && k<numel(CL)) 
                if ismember(cluster_ids(j),CL{k})
                    cl_a=length(CL{k})-1;
                end
                k=k+1;
            end
        end
        border_score_val(j)=sum((a-cluster_centers(:,cl)).^2)/(sum((a-cluster_centers(:,cl_nn)).^2)*(1+ml_a)*(1+cl_a));
    end
%     %from the top histogram with nbins or sqrt(length(cluster_ids))
%     h=histogram(border_score_val,floor(sqrt(length(cluster_ids))));
%     thresh_val=h.BinEdges(end-1);
%     clf;
%     %get top m*length(cluster_ids)/N
%     selected_ids=[selected_ids;cluster_ids(border_score_val>thresh_val)];
    num_pts_select=floor(m*length(cluster_ids)/N);
    [~, border_ids]=sort(border_score_val);
    selected_ids{i}=cluster_ids(border_ids(end-num_pts_select:end));
    clear border_score_val;
    
    if ~isempty(cluster_ids(border_ids(end-num_pts_select:end)))
        subplot_tight(r,c,plot_cnt);
        scatter(centroids(1,cluster_ids),centroids(2,cluster_ids),[],preds(cluster_ids),'co');
        hold on;
        scatter(centroids(1,cluster_ids(border_ids(end-num_pts_select:end))),centroids(2,cluster_ids(border_ids(end-num_pts_select:end))),'k*');
        xlim([0 43054]); %for S1
        ylim([0 29398]);
        set(gca,'xtick',[]);
        set(gca,'ytick',[]);
        set(gca,'xdir','reverse','ydir','reverse');
        %axis off ; 
        title(['Cluster ',num2str(cluster_ids_selected(i))]);
        plot_cnt=plot_cnt+1;
    end
end
saveas(gcf,fullfile(output_folder,strcat('border_score_split_merge_iter_',num2str(iter),'.png')));
   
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

