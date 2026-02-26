function result=perform_clustering_ids(Xall_r_centered,Xall_r,Xall_ind,trainSP_ind,ML,CL,ids_remaining,num_cluster_total);
    for i=1:numel(ML)
        ML_curr=ML{i};
        ML_new{i}=intersect(ML_curr,Xall_ind(ids_remaining));
    end
        %ML_ind CL_ind
    for i=1:numel(CL)
        CL_curr=CL{i};
        CL_new{i}=intersect(CL_curr,Xall_ind(ids_remaining));
    end
   
    %
    opts = mkopts_bjrnd(num_cluster_total);
    opts = mkopts_bj_MLCL(num_cluster_total, ids_remaining,trainSP_ind,ML_new',CL_new');
    opts.alpha = 10; % fixed during inference
    % opts.B0 = 0.05 * eye(size(Xall_r,1));
    opts.B0 = 1*diag(diag(Xall_r_centered(:,ids_remaining) * Xall_r_centered(:,ids_remaining)')) / size(Xall_r(:,ids_remaining),2);

    opts.get_q_of_z = 1;
    result = vdpgm_bj(Xall_r(:,ids_remaining), opts);
    
end

