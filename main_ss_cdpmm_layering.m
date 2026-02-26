close all; clear;%clc
addpath(genpath('../data'));
%addpath(genpath('/net/hico/data/users/hao/My_Experiments/2016_Semisupervised_clustering'));
addpath(genpath('DPMM_variational/vdpgm-bj'));
addpath(genpath('misc/'));
addpath(genpath('brain_criteria/'));
addpath(genpath('npy-matlab/'));
%%
rand('seed',0); randn('seed',0);

centroids=readNPY('NeuN_centroids_ver1.npy')';
features=readNPY('NeuN_features_ver1.npy')';

data_brain.centroids=centroids;
data_brain.features=features;

fraction_train = 0.4;

r = 2; % 

% tic
% matlabpool('open',8);
for ii=1:10
    % rand('seed',ii);
    % randn('seed',ii);
    % generate train and test data
     data = randomsubsampling_brain(data_brain,fraction_train);
%     trainX = data.X1(2:end,:); trainY = data.y1';
%     testX = data.X2(2:end,:); testY = data.y2';
%     trainX_ind = data.X1(1,:);
%     testX_ind = data.X2(1,:);
%     % trainX_ind = trainY;
    % testX_ind = 16:15+length(testY);
    trainX = data.features1; 
    testX = data.features2;
    trainX_c = data.centroids1;
    testX_c = data.centroids2;
    trainX_ind = data.ind1;
    testX_ind = data.ind2;
    % testX_ind = 16:15+length(testY);

    Xall = [trainX, testX];
    call = [trainX_c, testX_c];
    Xall_ind = [trainX_ind,testX_ind];

    % arrange data according to SP index
    % [Xall_ind, ind_sorted]=sort(Xall_ind);
    % Xall = Xall(:,ind_sorted);
    % Yall = Yall(ind_sorted);

    % must-link (between pixels)
    %symmetry constraint
    num_must_links=1000;
    
    
    %get must-link for criteria 1:everything close to each other and close cortical depth is a must-link
    ML1=must_link1(num_must_links,trainX,trainX_c);
    
    %get must-link for criteria 2:evertyhing symmertic and close cortical depth is a must-link
    ML2=must_link2(num_must_links,trainX,trainX_c); %%
    
    subplot(1,2,1);
    display_ML(ML1,trainX_c);
    title('Must-link constraint type 1');
    subplot(1,2,2);
    display_ML(ML2,trainX_c);
    title('Must-link constraint type 2');
    
    %get combined ML
    ML=[ML1;ML2];
    Z = cellfun(@(x)reshape(x,1,[],1),ML,'un',0);
    out = cell2mat(Z);
    
    k=1;
    for i=1:length(out)
        out_i=out(i,:);
        y_ind_1=find(ismember(out,out_i(1)));
        y_ind_2=find(ismember(out,out_i(2)));
        if length(y_ind_1)>1 || length(y_ind_2)>1
            y_ind_1, y_ind_2
        end
        ind=[unique(out(y_ind_1)),unique(out(y_ind_2))];%% MIGHT CAuse problems
        ML_final{k,1}=ind;
        k=k+1;
    end
    
    trainSP_ind={};
    CL={};
 
    % Normalization %think if needed for VPDMM
    [Xall_n, ~] = normalizationfcn(Xall,Xall,2);
    % PCA
    m = mean(Xall_n,2);
    Xall_n = bsxfun(@minus,Xall_n,m);
%     [T, Xall_r] = pca(Xall_n,r);
    % Xall_r = Xall;

    % Variational Inference
    % ML and CL constraints will be used in function mk_log_lambda()
    
    opts = mkopts_bjrnd(40);
    opts = mkopts_bj_MLCL(40, Xall_ind,trainSP_ind,ML,CL);
    opts.alpha = 10; % fixed during inference
    % opts.B0 = 0.05 * eye(size(Xall_r,1));
    %Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
    %opts.B0 = 1*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
    Xall_n_centered = (Xall_n - repmat(mean(Xall_n,2),1,size(Xall_n,2)));
    opts.B0 = 1*diag(diag(Xall_n_centered * Xall_n_centered')) / size(Xall_n,2);
    opts.get_q_of_z = 1;
    start_time = clock;
    result = vdpgm_bj(Xall_n, opts);
    run_time(ii) = etime(clock, start_time);
    [~, cluster_labels] = max(result.q_of_z, [], 2);
% 
% 
%     % delete small clusters
%     % THIS MIGHT NEED CHANGE
    tab = tabulate(cluster_labels);
    small_cluster_id = find(tab(:,2) < 20);
    small_id = ismember(cluster_labels, small_cluster_id);
    cluster_labels(find(small_id==1)) = [];
    call(:,find(small_id==1)) = [];
    Xall(:,find(small_id==1))=[];

    cluster_unique = unique(cluster_labels);
    for i = 1:length(cluster_unique)
        cluster_labels(find(cluster_labels==cluster_unique(i))) = i;
    end
% 
     num_cluster(ii) = length(unique(cluster_labels));
%     NMI(ii) = NormalizedMutualInfo(Yall, cluster_labels);
%     RI(ii) = RandIndex(Yall, cluster_labels);
% 
    clf;
    tsne_Xall=tsne(Xall');
    scatter(tsne_Xall(:,1),tsne_Xall(:,2),[],cluster_labels);
    colormap(jet);
    colorbar;
    title(['Clusters: ', num2str(num_cluster(ii))]);
    
    clf;
    scatter(call(1,:),call(2,:),[],cluster_labels);
    colormap(jet);
    colorbar;
    title([num2str(num_cluster(ii)),'Clusters found']);
end
% matlabpool close;
% toc
[mean(num_cluster) std(num_cluster)]
% [mean(num_cluster) mean(NMI) mean(RI)]% mean(run_time)]
% [std(num_cluster) std(NMI) std(RI) std(run_time)]

% X=Xall'; y=Yall'; y_cluster=cluster_labels;
