function [result, preds_clean,probs_clean] = run_clustering(num_cluster,ML,CL,Xall_ind,trainSP_ind,call,Xall_r)
    Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));

    opts = mkopts_bjrnd(num_cluster);
    opts = mkopts_bj_MLCL(num_cluster, Xall_ind,trainSP_ind,ML,CL);
    opts.alpha = 10; % fixed during inference
    % opts.B0 = 0.05 * eye(size(Xall_r,1));
    opts.B0 = 1*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);

    opts.get_q_of_z = 1;
    start_time = clock;
    result = vdpgm_bj(Xall_r, opts);
    run_time = etime(clock, start_time);
    [~, cluster_labels] = max(result.q_of_z, [], 2);

    %% CLUSTER CLEANING
    %if low population for a cluster, discard it
    
    probs_clean=cluster_cleaning(result,200);
    [~, preds_clean] = max(probs_clean, [], 2);
   
end

