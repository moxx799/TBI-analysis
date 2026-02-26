close all; clear;%clc
addpath(genpath('/net/hico/data/users/hao/My_Experiments/Data'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/2016_Semisupervised_clustering'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/DPMM_variational/vdpgm-bj'));
%%
% rand('seed',0); randn('seed',0);


load uh_labeled.mat; ori_data = uh_labeled;
load contest_uh_casi.mat; load contest_gt.mat;
uh_data = double(contest_uh_casi); uh_gt = double(contest_gt);
uh_data = reshape(uh_data, size(uh_data,1)*size(uh_data,2), size(uh_data,3));
uh_gt = reshape(uh_gt, size(uh_gt,1)*size(uh_gt,2), 1);
data_unlabeled = uh_data(find(uh_gt==0),:);


% load PaviaU_labeled.mat; ori_data = pu_labeled;
% load PaviaU.mat; load PaviaU_gt.mat;
% paviaU = reshape(paviaU, size(paviaU,1)*size(paviaU,2), size(paviaU,3));
% paviaU_gt = reshape(paviaU_gt, size(paviaU_gt,1)*size(paviaU_gt,2), 1);
% data_unlabeled = paviaU(find(paviaU_gt==0),:);


r = 20;


num_train = 10;
num_test = 100;


for ii=1:1
    ii
% generate train and test data
data = randomsubsampling(ori_data,'1',num_train);
trainX = data.X1; trainY = data.y1';

data1.X = data.X2; data1.y = data.y2;
data2 = randomsubsampling(data1,'1',num_test);
testX = data2.X1; testY = data2.y1';
Xu1 = data2.X2; %Yu1 = data2.y2';

Xu = [Xu1, data_unlabeled'];
P = randperm(size(Xu,2));
Xu_subset = Xu(:, P(1:50000)); % pu:50000, uh:100000


Xall = [trainX, Xu_subset];



% Normalization
[Xall_n, ~] = normalizationfcn(Xall,Xall,2);

% PCA
m = mean(Xall_n,2);
Xall_n = bsxfun(@minus,Xall_n,m);
[T, Xall_r] = pca(Xall_n,r);


        
% % Gibbs Sampling
% options = [];
% options.num_iters = 30;
% options.n_components = 30; % initial # components
% options.prior_r = 1e-1; % 1e-1, 1
% options.prior_alpha = 1; % Dirichlet prior 1, 5, 10, 20
% options.isSamplingDPparameter = 0; % update alpha or not
% % options.prior_S = 0.05 *eye(size(Xall_r,1)); % 0.05
% Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
% options.prior_S = 2*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
% 
% [hist_assignments, Ls] = dpmix_infer(Xall_r', options);
% 
% cluster_labels = zeros(size(Xall_r,2),1);
% [~, sample_id] = max(Ls(end-9:end));
% sample_id = options.num_iters - 10 + sample_id;
% for j = 1:length(cluster_labels)
%     cluster_labels(j) = find(hist_assignments{end}(j,:)==1);
% end



% Variational Inference
opts = mkopts_bjrnd(50);
opts.alpha = 10; % fixed during inference
% opts.B0 = 0.05 * eye(size(Xall_r,1));
Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
opts.B0 = 10*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
opts.get_q_of_z = 1;
start_time = clock;
result = vdpgm_bj(Xall_r, opts);
run_time(ii) = etime(clock, start_time);
[~, cluster_labels] = max(result.q_of_z, [], 2);




% delete small clusters
tab = tabulate(cluster_labels);
small_cluster_id = find(tab(:,2) < 20);
small_id = ismember(cluster_labels, small_cluster_id);
cluster_labels(find(small_id==1)) = [];
% Yall(find(small_id==1)) = [];
Xall(:,find(small_id==1)) = [];

cluster_unique = unique(cluster_labels);
for i = 1:length(cluster_unique)
    cluster_labels(find(cluster_labels==cluster_unique(i))) = i;
end


num_cluster(ii) = length(unique(cluster_labels));
% NMI(ii) = NormalizedMutualInfo(Yall, cluster_labels);
% RI(ii) = RandIndex(Yall, cluster_labels);

end

[mean(num_cluster)]% mean(NMI) mean(RI)]
% [std(num_cluster) std(NMI) std(RI)]

X_l=trainX'; y_l=trainY';
X_u=Xall'; c_u=cluster_labels;
X_t=testX'; y_t=testY';


