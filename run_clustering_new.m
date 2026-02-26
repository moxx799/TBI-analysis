function [result, preds_clean,probs_clean] = run_clustering_new(ids_remaining, num_cluster,ML,CL,Xall_ind,trainSP_ind,call,Xall_r)
    ML_new=cell(length(ML),1);
    CL_new=cell(length(CL),1);
    
    for i=1:numel(ML)
        out=cell2mat(ML(i));
        if ~isempty(out)
            updated_out=[];
            for j=1:length(out)
                updated_out=[updated_out;find(ids_remaining==out(j))];
            end
            ML_new{i,1}=updated_out';
        end
    end
     
    for i=1:numel(CL)
        out=cell2mat(CL(i));
        if ~isempty(out)
            updated_out=[];
            for j=1:length(out)
                updated_out=[updated_out;find(ids_remaining==out(j))];
            end
            CL_new{i,1}=updated_out';
        end
    end
    
    Xall_r=Xall_r(:,ids_remaining);
    Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));

    opts = mkopts_bjrnd(num_cluster);
    opts = mkopts_bj_MLCL(num_cluster, Xall_ind(ids_remaining),trainSP_ind,ML_new,CL_new);
    opts.alpha = 10; % fixed during inference
    % opts.B0 = 0.05 * eye(size(Xall_r,1));
    opts.B0 = 1*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);

    opts.get_q_of_z = 1;
    start_time = clock;
    result = vdpgm_bj(Xall_r, opts);
    run_time = etime(clock, start_time);
    [~, cluster_labels] = max(result.q_of_z, [], 2);

    %% CLUSTER CLEANING
    %if low population (than 5%) for a cluster, discard it
    thresh=floor(size(Xall_r,2)*2/100);
    
    probs_clean=cluster_cleaning(result,thresh);
    [~, preds_clean] = max(probs_clean, [], 2);
   
end

