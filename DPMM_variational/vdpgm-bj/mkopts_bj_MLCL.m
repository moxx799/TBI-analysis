function opts = mkopts_bj_MLCL(T, X_ind,trainSP_ind,ML,CL)

opts.algorithm = 'bj';
opts.use_kd_tree = 0;
opts.sis = 0;
opts.initial_K = T;
opts.do_greedy = 0;
opts.do_split = 0;
opts.do_merge = 0;
opts.do_sort = 0;

opts.ML = ML;
opts.CL = CL;

% random initialization with ML and CL constraints
q_of_z = zeros(length(X_ind), T);  
table_id = ceil(T * rand(size(ML,1),1));
for g = 1:size(ML,1) % for each linked group
    for t = 1:length(ML{g})
        q_of_z(ML{g}(t),table_id(g)) = 1;
    end
end
for c = 1:size(trainSP_ind,1)
    for t = 1:length(trainSP_ind{c})
        ct_ind = find(X_ind == trainSP_ind{c}(t));        
        q_of_z( ct_ind, :) = zeros(length(ct_ind), T);
        q_of_z( ct_ind, c) = 1;
    end
end

opts.q_of_z = q_of_z;

