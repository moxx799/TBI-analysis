close all; clear;%clc
addpath(genpath('/net/hico/data/users/hao/My_Experiments/Data'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/2016_Semisupervised_clustering'));
addpath(genpath('DPMM_variational/vdpgm-bj'));
%%
% rand('seed',0); randn('seed',0);

load uh_labeled_ind_sp10000_L01_merge10_sp3618.mat; ori_data = uh_labeled_ind_sp;
load contest_uh_casi.mat; load contest_gt.mat;
uh_data = double(contest_uh_casi); uh_gt = double(contest_gt);
uh_data = reshape(uh_data, size(uh_data,1)*size(uh_data,2), size(uh_data,3));
uh_gt = reshape(uh_gt, size(uh_gt,1)*size(uh_gt,2), 1);

load uh_sp10000_L01_merge10_sp3618_labels.mat;
uh_sp = reshape(sp_labels, size(sp_labels,1)*size(sp_labels,2), 1);

data_unlabeled = uh_data(find(uh_gt==0),:);
data_unlabeled_sp = uh_sp(find(uh_gt==0),:);



% load PaviaU_labeled_ind_sp1855_L01.mat;
% load PaviaU.mat; load PaviaU_gt.mat;
% paviaU = reshape(paviaU, size(paviaU,1)*size(paviaU,2), size(paviaU,3));
% paviaU_gt = reshape(paviaU_gt, size(paviaU_gt,1)*size(paviaU_gt,2), 1);
% 
% load pu_sp1855_L01_labels.mat;
% paviaU_sp = reshape(sp_labels, size(sp_labels,1)*size(sp_labels,2), 1);
% 
% data_unlabeled = paviaU(find(paviaU_gt==0),:);
% data_unlabeled_sp = paviaU_sp(find(paviaU_gt==0),:);




num_train = 10;
num_test = 100;

r = 20; % 

% tic
% matlabpool('open',8);
for ii=1:1
% generate train and test data
data = randomsubsampling(ori_data,'1',num_train);
trainX = data.X1(2:end,:); trainY = data.y1'; trainX_ind = data.X1(1,:);

data1.X = data.X2; data1.y = data.y2;
data2 = randomsubsampling(data1,'1',num_test);
testX = data2.X1(2:end,:); testY = data2.y1'; testX_ind = data2.X1(1,:);
Xu1 = data2.X2(2:end,:); Yu1 = data2.y2'; Xu1_ind = data2.X2(1,:);

Xu = [Xu1, data_unlabeled'];
Xu_ind = [Xu1_ind, data_unlabeled_sp'];
P = randperm(size(Xu,2));
Xu_subset = Xu(:, P(1:50000));
Xu_ind_subset = Xu_ind(:, P(1:50000));



Xall = [trainX, Xu_subset];
Xall_ind = [trainX_ind, Xu_ind_subset];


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
% % [hist_assignments, Ls] = dpmix_infer(Xall_r', options);
% [hist_assignments, Ls] = constrained_dpmix_infer(...
%     Xall_r', Xall_ind, trainSP_ind, ML, CL, options);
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
opts = mkopts_bj_MLCL(60, Xall_ind,trainSP_ind,ML,CL); %%
opts.alpha = 10; % fixed during inference
% opts.B0 = 0.05 * eye(size(Xall_r,1));
Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
opts.B0 = 20*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2); %%
opts.get_q_of_z = 1;
start_time = clock;
result = vdpgm_bj(Xall_r, opts);
% run_time(ii) = etime(clock, start_time);
[~, cluster_labels] = max(result.q_of_z, [], 2);



% delete small clusters
tab = tabulate(cluster_labels);
small_cluster_id = find(tab(:,2) < 20);
small_id = ismember(cluster_labels, small_cluster_id);
cluster_labels(find(small_id==1)) = [];
% Yall(find(small_id==1)) = [];
Xall(:,find(small_id==1))=[];

cluster_unique = unique(cluster_labels);
for i = 1:length(cluster_unique)
    cluster_labels(find(cluster_labels==cluster_unique(i))) = i;
end


num_cluster(ii) = length(unique(cluster_labels));
% NMI(ii) = NormalizedMutualInfo(Yall, cluster_labels);
% RI(ii) = RandIndex(Yall, cluster_labels);

end
% matlabpool close;
% toc

[mean(num_cluster)]% mean(NMI) mean(RI)]% mean(run_time)]
% [std(num_cluster) std(NMI) std(RI) std(run_time)]


%% save the following variables to mat file
X_l=trainX'; y_l=trainY'; %% XL, YL
X_u=Xall'; c_u=cluster_labels; %% X, Z
X_t=testX'; y_t=testY';


