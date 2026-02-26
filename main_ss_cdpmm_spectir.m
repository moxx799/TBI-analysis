close all; clear;%clc
addpath(genpath('/net/hico/data/users/hao/My_Experiments/Data'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/2016_Semisupervised_clustering'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/DPMM_variational/vdpgm-bj'));
%%
% rand('seed',0); randn('seed',0);

load spectir_labeled_SPindex.mat;


r = 20; % uh,pu=20; galv=10

% Xall = ori_data.X(2:end,:);
% Yall = ori_data.y;
% Xall_ind = ori_data.X(1,:);


% % Normalization
% [Xall_n, ~] = normalizationfcn(Xall,Xall,2);
% 
% % PCA
% m = mean(Xall_n,2);
% Xall_n = bsxfun(@minus,Xall_n,m);
% [T, Xall_r] = pca(Xall_n,r);


num_train = 10;

% for ii=1:1
% generate train and test data
data = randomsubsampling(ori_data,'1',num_train);
trainX = data.X1(2:end,:); trainY = data.y1';
testX = data.X2(2:end,:); testY = data.y2';
trainX_ind = data.X1(1,:);
testX_ind = data.X2(1,:);

Xall = [trainX, testX];
Yall = [trainY, testY];
Xall_ind = [trainX_ind,testX_ind];



% must-link (between pixels)
ML = cell(length(unique(Xall_ind)),1);
k=1;
group_ind = unique(Xall_ind);
for i = group_ind
    ind = find(Xall_ind==i);
    ML{k,1} = ind;
    k = k+1;
end

% cannot-link (between groups/superpixels)
num_c = length(unique(trainY));
trainSP_ind = cell(num_c,1);
for c=1:num_c
    trainSP_ind{c,1} = unique(trainX_ind(find(trainY==c)));
end
CL = cell(size(ML));
for c=1:num_c
    for j=1:length(trainSP_ind{c})
        for cc=1:num_c
            if cc ~= c
                for t=1:length(trainSP_ind{cc,1})                    
                    CL{group_ind == trainSP_ind{c}(j),1} = ...
                        [CL{group_ind == trainSP_ind{c}(j),1}, ...
                        find(group_ind == trainSP_ind{cc}(t))];
                end
            end
        end
    end
end


% Normalization
[Xall_n, ~] = normalizationfcn(Xall,Xall,2);
% PCA
m = mean(Xall_n,2);
Xall_n = bsxfun(@minus,Xall_n,m);
[T, Xall_r] = pca(Xall_n,r);
% Xall_r = Xall;


% % Gibbs Sampling
% options = [];
% options.num_iters = 30;
% options.n_components = 40; % initial # clusters
% options.prior_r = 1e-1; % 1e-1, 1
% options.prior_alpha = 1; % Dirichlet prior 1, 5, 10, 20
% options.isSamplingDPparameter = 0; % update alpha or not
% % options.prior_S = 0.05 *eye(size(Xall_r,1)); % 0.05
% Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
% options.prior_S = 2*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
% % options.isMRF = 0;options.MRF_start = 5; options.MRF_lambda = 1;
% 
% start_time = clock;
% [hist_assignments, Ls] = dpmix_infer(Xall_r', options);
% % [hist_assignments] = dpmix_infer_mrf_sp(Xall_r',Xall_ind, options);
% % [hist_assignments, Ls] = constrained_dpmix_infer(...
% %     Xall_r', Xall_ind, trainSP_ind, ML, CL, options);
% run_time(ii) = etime(clock, start_time);
% cluster_labels = zeros(size(Xall_r,2),1);
% [~, sample_id] = max(Ls(end-9:end));
% sample_id = options.num_iters - 10 + sample_id; 
% for j = 1:length(cluster_labels)
%     cluster_labels(j) = find(hist_assignments{end}(j,:)==1);
% end



% Variational Inference
% ML and CL constraints will be used in function mk_log_lambda()
% opts = mkopts_bjrnd(40);
opts = mkopts_bj_MLCL(40, Xall_ind,trainSP_ind,ML,CL);
opts.alpha = 10; % fixed during inference
% opts.B0 = 0.05 * eye(size(Xall_r,1));
Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
opts.B0 = 1*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
opts.get_q_of_z = 1;
start_time = clock;
result = vdpgm_bj(Xall_r, opts);
[~, cluster_labels] = max(result.q_of_z, [], 2);



% delete small clusters
tab = tabulate(cluster_labels);
small_cluster_id = find(tab(:,2) < 20);
small_id = ismember(cluster_labels, small_cluster_id);
cluster_labels(find(small_id==1)) = [];
Yall(find(small_id==1)) = [];
Xall(:,find(small_id==1))=[];

cluster_unique = unique(cluster_labels);
for i = 1:length(cluster_unique)
    cluster_labels(find(cluster_labels==cluster_unique(i))) = i;
end


num_cluster = length(unique(cluster_labels));
NMI = NormalizedMutualInfo(Yall, cluster_labels);
RI = RandIndex(Yall, cluster_labels);


[num_cluster NMI RI]

% X=Xall'; y=Yall'; y_cluster=cluster_labels;
X_l=trainX'; y_l=trainY';
X_u=Xall';   c_u=cluster_labels;
X_t=testX';  y_t=testY';


