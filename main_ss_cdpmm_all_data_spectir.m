close all; %clear;%clc
addpath(genpath('/net/hico/data/users/hao/My_Experiments/Data'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/2016_Semisupervised_clustering'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/DPMM_variational/vdpgm-bj'));



load spectir_labeled_all_SPindex.mat;

%%
% img1 = double(imread('spectir_cropped1.tif'));
% img1 = reshape(img1, size(img1,1)*size(img1,2), size(img1,3));
% img2 = double(imread('spectir_cropped2.tif'));
% img2 = reshape(img2, size(img2,1)*size(img2,2), size(img2,3));
% img3 = double(imread('spectir_cropped3.tif'));
% img3 = reshape(img3, size(img3,1)*size(img3,2), size(img3,3));
% img4 = double(imread('spectir_cropped4.tif'));
% img4 = reshape(img4, size(img4,1)*size(img4,2), size(img4,3));
% spectir = [img1;img2;img3;img4];
% 
% clear img1 img2 img3 img4
% 
% 
% load spectir_gt_cropped1.mat;
% spectir_gt1 = reshape(spectir_gt1, size(spectir_gt1,1)*size(spectir_gt1,2), 1);
% load spectir_gt_cropped2.mat;
% spectir_gt2 = reshape(spectir_gt2, size(spectir_gt2,1)*size(spectir_gt2,2), 1);
% load spectir_gt_cropped3.mat;
% spectir_gt3 = reshape(spectir_gt3, size(spectir_gt3,1)*size(spectir_gt3,2), 1);
% load spectir_gt_cropped4.mat;
% spectir_gt4 = reshape(spectir_gt4, size(spectir_gt4,1)*size(spectir_gt4,2), 1);
% spectir_gt = [spectir_gt1; spectir_gt2; spectir_gt3; spectir_gt4];
% 
% clear spectir_gt1 spectir_gt2 spectir_gt3 spectir_gt4
% 
% 
% load spectir_cropped1_sp40000_L02_labels.mat;
% spectir_sp1 = reshape(sp_labels, size(sp_labels,1)*size(sp_labels,2), 1);
% load spectir_cropped2_sp1000_L02_labels.mat;
% spectir_sp2 = reshape(sp_labels, size(sp_labels,1)*size(sp_labels,2), 1);
% load spectir_cropped3_sp1000_L02_labels.mat;
% spectir_sp3 = reshape(sp_labels, size(sp_labels,1)*size(sp_labels,2), 1);
% load spectir_cropped4_sp5000_L02_labels.mat;
% spectir_sp4 = reshape(sp_labels, size(sp_labels,1)*size(sp_labels,2), 1);
% spectir_sp = [spectir_sp1; spectir_sp2; spectir_sp3; spectir_sp4];
% 
% clear spectir_sp1 spectir_sp2 spectir_sp3 spectir_sp4
% 
% data_unlabeled = spectir(find(spectir_gt==0),:);
% data_unlabeled_sp = spectir_sp(find(spectir_gt==0),:);
% 
% clear spectir


%%
% rand('seed',0); randn('seed',0);

num_train = 10;
% num_test = 60;

r = 20;

% generate train and test data
data = randomsubsampling(ori_data,'1',num_train);
trainX = data.X1(2:end,:); trainY = data.y1'; trainX_ind = data.X1(1,:);
testX = data.X2(2:end,:); testY = data.y2'; testX_ind = data.X2(1,:);

% data1.X = data.X2; data1.y = data.y2;
% data2 = randomsubsampling(data1,'1',num_test);
% testX = data2.X1(2:end,:); testY = data2.y1'; testX_ind = data2.X1(1,:);
% Xu1 = data2.X2(2:end,:); Yu1 = data2.y2'; Xu1_ind = data2.X2(1,:);

% Xu = [Xu1, data_unlabeled'];
% Xu_ind = [Xu1_ind, data_unlabeled_sp'];
P = randperm(size(data_unlabeled,1));
Xu_subset = data_unlabeled(P(1:50000), :);
Xu_ind_subset = data_unlabeled_sp(P(1:50000), 1);
Xu_subset = [testX, Xu_subset'];
Xu_ind_subset = [testX_ind, Xu_ind_subset'];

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
% opts = mkopts_bjrnd(60);
opts = mkopts_bj_MLCL(60, Xall_ind,trainSP_ind,ML,CL);
opts.alpha = 10; % fixed during inference
% opts.B0 = 0.05 * eye(size(Xall_r,1));
Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
opts.B0 = 30*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
opts.get_q_of_z = 1;
start_time = clock;
result = vdpgm_bj(Xall_r, opts);
% run_time(ii) = etime(clock, start_time);
[~, cluster_labels] = max(result.q_of_z, [], 2);


NormalizedMutualInfo(testY, cluster_labels(1:size(testY,2)))
RandIndex(testY, cluster_labels(1:size(testY,2)))


% delete small clusters
tab = tabulate(cluster_labels);
small_cluster_id = find(tab(:,2) < 40);
small_id = ismember(cluster_labels, small_cluster_id);
cluster_labels(find(small_id==1)) = [];
Xall(:,find(small_id==1))=[];


cluster_unique = unique(cluster_labels);
for i = 1:length(cluster_unique)
    cluster_labels(find(cluster_labels==cluster_unique(i))) = i;
end


num_cluster = length(unique(cluster_labels))


X_l=trainX'; y_l=trainY';
X_u=Xall';   c_u=cluster_labels;
X_t=testX';  y_t=testY';


