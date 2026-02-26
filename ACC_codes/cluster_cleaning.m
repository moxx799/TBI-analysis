function probs = cluster_cleaning(dpmm_results,population_thresh)
    probs=dpmm_results.q_of_z;
    [N,~]=size(probs);
    [~, preds] = max(probs, [], 2);
    tab = tabulate(preds);
    % make its probability for this classes zero and re-normalize
    probs(:,tab(:,2) < population_thresh)=0;
    for i=1:N
        probs(i,:)=probs(i,:)/sum(probs(1,:));
    end
end

