function [new_preds, new_probs] = map_preds(prev_preds, preds_clean, probs_clean,num_cluster_total,im1,call,depth)
%sort by cluster sizes
new_preds=zeros(size(preds_clean));

prev_preds_unique=unique(prev_preds);
%plotColors = jet(num_cluster_total);

elem_count = histc(prev_preds,prev_preds_unique);
[elem_count, sorted_prev_idx] = sort(elem_count,'descend');

new_lbls_done=[];
prev_lbls_used=[];
%capture old values and then allocate new
for i=1:length(sorted_prev_idx)
    [id,~]=max(preds_clean(prev_preds==prev_preds_unique(sorted_prev_idx(i))));
    if ~any(ismember(new_lbls_done,id))
        new_preds(preds_clean==id)=prev_preds_unique(sorted_prev_idx(i));
        new_lbls_done=[new_lbls_done;id];
        prev_lbls_used=[prev_lbls_used;prev_preds_unique(sorted_prev_idx(i))];
    end
end

lbls_left=setdiff(unique(preds_clean),new_lbls_done);
extra_lbls_avail=setdiff(1:num_cluster_total,prev_lbls_used);
new_lbls=randsample(extra_lbls_avail,length(lbls_left),true);
new_probs=probs_clean;
for j=1:length(lbls_left)
    new_preds(preds_clean==lbls_left(j))=new_lbls(j);
    temp=new_probs(:,lbls_left(j));
    new_probs(:,lbls_left(j))=new_probs(:,new_lbls(j));
    new_probs(:,new_lbls(j))=temp;
end

% unique_preds=unique(new_preds);
% 
% subplot(1,2,1);
% imshow(im1);
% hold on;
% for j=1:length(prev_preds_unique)
%     %j, unique_preds(j)
%     call_j=call(:,prev_preds==prev_preds_unique(j));
%     h1=plot(call_j(1,:),call_j(2,:),'o','Color',plotColors(prev_preds_unique(j),:),'MarkerSize',2);
%     %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
%     set(h1, 'markerfacecolor', get(h1, 'color'));
%     hold on;
% end
% 
% subplot(1,2,2);
% imshow(im1);
% hold on;
% for j=1:length(unique_preds)
%     %j, unique_preds(j)
%     call_j=call(:,new_preds==unique_preds(j));
%     h1=plot(call_j(1,:),call_j(2,:),'o','Color',plotColors(unique_preds(j),:),'MarkerSize',2);
%     %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
%     set(h1, 'markerfacecolor', get(h1, 'color'));
%     hold on;
% end

end

