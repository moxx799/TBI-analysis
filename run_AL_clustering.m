function [] = run_AL_clustering(varargin)
    addpath(genpath('../data'));
    addpath(genpath('DPMM_variational/vdpgm-bj'));
    addpath(genpath('misc/'));
    addpath(genpath('brain_criteria/'));
    addpath(genpath('npy-matlab/'));
    addpath(genpath('ACC_codes/'));
    %run_AL_clustering('CORTICAL_ID',1,'OUTPUT_DIR','results_S3_top','REGION',1,'Features_PATH','C:\Aditi\datasets\50_plex\S3\NeuN_features_ver1.npy','Centroids_PATH','C:\Aditi\datasets\50_plex\S3\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Aditi\datasets\50_plex\S3\new\NeuN_new.png','MASK_DIR','C:\Aditi\datasets\50_plex\S3')
    %run_AL_clustering('CORTICAL_ID',1,'OUTPUT_DIR','results_S2_top','REGION',1,'Features_PATH','C:\Aditi\datasets\50_plex\S2\NeuN_features_ver1.npy','Centroids_PATH','C:\Aditi\datasets\50_plex\S2\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Aditi\datasets\50_plex\S2\new\NeuN_new.png','MASK_DIR','C:\Aditi\datasets\50_plex\S2')
    
    %run_AL_clustering('Features_PATH','C:\Aditi\datasets\TBI\G3_mFPI_Vehicle\G3_BR#14_HC_11L\NeuN_features_ver1.npy','Centroids_PATH','C:\Aditi\datasets\TBI\G3_mFPI_Vehicle\G3_BR#14_HC_11L\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Aditi\datasets\TBI\G3_mFPI_Vehicle\G3_BR#14_HC_11L\new\NeuN_new.png','MASK_DIR','C:\Aditi\datasets\TBI\G3_mFPI_Vehicle\G3_BR#14_HC_11L')
    %run_AL_clustering('OUTPUT_DIR','results_S2_bottom','REGION',2,'Features_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S2\NeuN_features_ver1.npy','Centroids_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S2\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S2\new\NeuN_new.png','MASK_DIR','C:\Users\ee11b\Layer_Clustering\features\50_plex\S2')
    %run_AL_clustering('OUTPUT_DIR','results_S3_bottom','REGION',2,'Features_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S3\NeuN_features_ver1.npy','Centroids_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S3\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S3\new\NeuN_new.png','MASK_DIR','C:\Users\ee11b\Layer_Clustering\features\50_plex\S3')
    %run_AL_clustering('OUTPUT_DIR','results_S3_top','REGION',1,'Features_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S3\NeuN_features_ver1.npy','Centroids_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S3\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Users\ee11b\Layer_Clustering\features\50_plex\S3\new\NeuN_new.png','MASK_DIR','C:\Users\ee11b\Layer_Clustering\features\50_plex\S3')
    %run_AL_clustering('OUTPUT_DIR','results_G4_BR#16_HC_10R','REGION',0,'Features_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#16_HC_10R\NeuN_features_ver1.npy','Centroids_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#16_HC_10R\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#16_HC_10R\new\NeuN_new.png','MASK_DIR','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#16_HC_10R')
    %run_AL_clustering('OUTPUT_DIR','results_G4_BR#17_HC_12L','REGION',0,'Features_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#17_HC_12L\NeuN_features_ver1.npy','Centroids_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#17_HC_12L\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#17_HC_12L\new\NeuN_new.png','MASK_DIR','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#17_HC_12L')
    %run_AL_clustering('OUTPUT_DIR','results_G4_BR#11_HC_11L','REGION',0,'Features_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#11_HC_11L\NeuN_features_ver1.npy','Centroids_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#11_HC_11L\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#11_HC_11L\new\NeuN_new.png','MASK_DIR','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#11_HC_11L')
    %run_AL_clustering('OUTPUT_DIR','results_G4_BR#19_HC_12R','REGION',0,'Features_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#19_HC_12R\NeuN_features_ver1.npy','Centroids_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#19_HC_12R\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#19_HC_12R\new\NeuN_new.png','MASK_DIR','C:\Users\ee11b\Layer_Clustering\features\TBI\G4_mFPI_Li+VPA\G4_BR#19_HC_12R')
    %run_AL_clustering('OUTPUT_DIR','results_G3_BR#18_HC_14L','REGION',0,'Features_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G3_mFPI_Vehicle\G3_BR#18_HC_14L\NeuN_features_ver1.npy','Centroids_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G3_mFPI_Vehicle\G3_BR#18_HC_14L\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Users\ee11b\Layer_Clustering\features\TBI\G3_mFPI_Vehicle\G3_BR#18_HC_14L\new\NeuN_new.png','MASK_DIR','C:\Users\ee11b\Layer_Clustering\features\TBI\G3_mFPI_Vehicle\G3_BR#18_HC_14L')
    %run_AL_clustering('OUTPUT_DIR','results_G3_BR#18_HC_14L','REGION',0,'Features_PATH','C:\Aditi\datasets\TBI\G3_mFPI_Vehicle\G3_BR#18_HC_14L\NeuN_features_ver1.npy','Centroids_PATH','C:\Aditi\datasets\TBI\G3_mFPI_Vehicle\G3_BR#18_HC_14L\NeuN_centroids_ver1.npy','NeuN_PATH','C:\Aditi\datasets\TBI\G3_mFPI_Vehicle\G3_BR#18_HC_14L\new\NeuN_new.png','MASK_DIR','C:\Aditi\datasets\TBI\G3_mFPI_Vehicle\G3_BR#18_HC_14L')

    %% LOAD ALL INPUTS
    defaultFeaturePath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\NeuN_features.npy';
    defaultCentroidPath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\NeuN_centroids.npy';
    defaultOUTPUTdir='results_S1_debug';
    defaultHEALTHYbrain=0; %0 for injured brain
    defaultcompressedNeuNPath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\new\NeuN_new.png';
    defaultREGION=1; %0 for whole, 1 for top, 2 for bottom
    defaultMASKdir='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\'; %top and bottom masks
    defaultCorticalID=3; %3 for S1
    
    p=inputParser;

    addParameter(p,'Features_PATH',defaultFeaturePath,@ischar);
    addParameter(p,'Centroids_PATH',defaultCentroidPath,@ischar);
    addParameter(p,'OUTPUT_DIR',defaultOUTPUTdir,@ischar);
     addParameter(p,'HEALTHY',defaultHEALTHYbrain,@isnumeric);
    addParameter(p,'NeuN_PATH',defaultcompressedNeuNPath,@ischar);
    addParameter(p,'REGION',defaultREGION,@isnumeric);
    addParameter(p, 'MASK_DIR',defaultMASKdir, @ischar);
    addParameter(p, 'CORTICAL_ID',defaultCorticalID, @isnumeric);
    parse(p,varargin{:});
    
    %% GET FEATURES AND CENTROIDS and cortical depth
    rand('seed',0); randn('seed',0);
    centroids=readNPY(p.Results.Centroids_PATH);
    features=readNPY(p.Results.Features_PATH);
    cortical_id=p.Results.CORTICAL_ID; %for TBI
    %cortical_id=4;
    
    if contains(p.Results.Centroids_PATH,'S1')
        features=features(:,3:end);
        ids=[1,2,4,5,6];
        features=features(:,ids);
    end
    %% LOAD DISPLAY IMAGE
    im=imread(p.Results.NeuN_PATH);
    im1(:,:,1)=imadjust(im);
    im1(:,:,2)=imadjust(im);
    im1(:,:,3)=imadjust(im);
    clear im;
    
    %% CREATE OUTPUT DIR
    output_folder=strcat('../whole_pipeline/',p.Results.OUTPUT_DIR);
    if ~exist(output_folder, 'dir')
       mkdir(output_folder)
    end
    
    %% REGION SELECTION
    [centroids,features]=region_of_operation(centroids,features,p.Results.REGION,p.Results.MASK_DIR);
    
    %% PARAMS
    
    pca_on=false;%true;
    r = 5;
    fraction_train = 0.4;
    %symmetry constraint
    num_must_links=5; %5
    
    data_brain.centroids=centroids;
    data_brain.features=features;
    
    %% generate train and test data
    data = randomsubsampling_brain(data_brain,fraction_train);

    trainX = data.features1; 
    testX = data.features2;
    trainX_c = data.centroids1;
    testX_c = data.centroids2;
    trainX_ind = data.ind1;
    testX_ind = data.ind2;
    
    Xall = [trainX, testX];
    call = [trainX_c, testX_c];
    Xall_ind = [trainX_ind,testX_ind];
    
    writeNPY(call,fullfile(output_folder,'centroids_ordered.npy'));
    writeNPY(Xall,fullfile(output_folder,'features_ordered.npy'));
    writeNPY(Xall_ind,fullfile(output_folder,'ids_ordered.npy'));
    
    cortical_depth=Xall(cortical_id,:);
    %% INITAILIZE MUST-LINKS AND CANNOT_LINKS
    %based on thickness info 
    %select a healthy region in the image for thickness priors
    rect_pos=[5000,3000,13000-5000,8000-3000];
    clf;
    imshow(im1);
    hold on;
    rectangle('Position',rect_pos,'Edgecolor', 'r');
    new_rect=input('Is this a good region? (Enter Y/N) (A good region is defined a healthy subregion belonging to primary somatosensory barrel field','s');
    if new_rect=='N' || new_rect=='n'
        disp('Make a new rectangle');
        rect=drawrectangle('SelectedColor','blue');
        rect_pos=rect.Position;
    end
    
    ML = must_link_thickness(cortical_depth,call,rect_pos);
    
    %get must-link for criteria 1:everything close to each other and close cortical depth is a must-link
    %ML2=must_link1(ML1,num_must_links,cortical_depth,call);
    
    %removed coz not helpful for tbi
    %get must-link for criteria 2:evertyhing symmertic and close cortical depth is a must-link
%     if p.Results.HEALTHY
%         ML3=must_link2(ML2,num_must_links,Xall,call,cortical_depth); %%
%     else
%         ML2={};
%     end
    
    %display ML1 and Ml2 
%     subplot(1,2,1);
%     display_ML3(ML1,call);
%     title('Must-link constraint type 3');
%     subplot(1,2,2);
%     display_ML3(ML2,call);
%     title('Must-link constraint type 1');
    clf;
    display_ML3(ML,call);
    
    %get combined ML
    %ML=ML1;%combine_ML(ML1,ML2);
    trainSP_ind={};
    CL=cell(length(ML),1);
    
    %% FEATURE NORMALIZATION
    if pca_on
        % PCA
        m = mean(Xall,2);
        Xall_n = bsxfun(@minus,Xall,m);
        [~, Xall_r] = pca(Xall_n,r);
    else
        Xall_r=Xall;
    end
    Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));

    %% INITIALIZATIONS
    
    total_iter=10;
    ML_labeled=zeros(1,total_iter);
    CL_labeled=zeros(1,total_iter);
    ml_fullfiled_frac=zeros(1,total_iter);
    cl_fullfiled_frac=zeros(1,total_iter);
    free_energy=zeros(1,total_iter);
    num_cluster=zeros(1,total_iter);
    
    iter=1;
    num_cluster_total=30;
    plotColors = jet(num_cluster_total);
    
    %initial clustering
    init_const=size(ML,1);
    
    opts = mkopts_bjrnd(num_cluster_total);
    opts = mkopts_bj_MLCL(num_cluster_total, Xall_ind,trainSP_ind,ML,CL);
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
    
    [ml_constrained,cl_constrained]=percent_constrained(preds_clean,ML,CL);

    prev_preds=save_clustering_results(preds_clean,probs_clean, call,iter,plotColors,im1,output_folder);
    
     ML_labeled(iter)=size(ML,1);
     CL_labeled(iter)=size(CL,1);
     ml_fullfiled_frac(iter)=ml_constrained;
     cl_fullfiled_frac(iter)=cl_constrained;

     num_cluster(iter) = length(unique(preds_clean));
     free_energy(iter) = result.free_energy;
         
    total_const=init_const;
    iter=iter+1;
    
    
    while iter<=total_iter

        %receive new constarints
        %% GET HIGHEST BORDER SCORE POINTS from each CLUSTER
        selected_ids = get_all_border_scores(preds_clean,probs_clean,result,Xall_r,call,ML,CL,iter,output_folder);

        %% GET UNCERTAINTY SCORES FOR THE SELECTED IDS
        scores=get_uncertainty_scores(selected_ids,preds_clean,call',ML,CL,4);

        %% GET PAIRS TO BE LABELED 10
        [pairs_X,pairs_Y] = pairs_to_label(scores,preds_clean,Xall_r,ML,CL,selected_ids,10);

        %% GET LABELS AND UPDATE CONSTRAINTS
        [ML_new_auto,CL_new_auto,num_const] = get_labels(call,pairs_X,pairs_Y,im1);
        %extend through symmetry
        %ML_new_auto_symm=extend_constraints_symmetry(ML_new_auto,call,cortical_depth,num_must_links);
        %extend through proximity
        %ML_new_auto_prox=extend_constraints_proximity(ML_new_auto,call,cortical_depth,num_must_links);
        %combine these
        %ML_auto_com=combine_ML_symm_prox(ML_new_auto_symm,ML_new_auto_prox);
  
        %% UPDATE ML and CLzxxsz xc s
        if num_const>0
            [ML,CL]=update_constraints(ML,CL,ML_new_auto,CL_new_auto);
        end

        %% NEW CLUSTERING
        opts = mkopts_bjrnd(num_cluster_total);
        opts = mkopts_bj_MLCL(num_cluster_total, Xall_ind,trainSP_ind,ML,CL);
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
        
        new_preds=map_preds(prev_preds,preds_clean,num_cluster_total,im1,call,cortical_depth);
        preds_clean=new_preds;
        
        [ml_constrained,cl_constrained]=percent_constrained(preds_clean,ML,CL);

        prev_preds=save_clustering_results(preds_clean,probs_clean, call,iter,plotColors,im1,output_folder);

        ML_labeled(iter)=size(ML,1);
        CL_labeled(iter)=size(CL,1);
        ml_fullfiled_frac(iter)=ml_constrained;
        cl_fullfiled_frac(iter)=cl_constrained;

        num_cluster(iter) = length(unique(preds_clean));
        free_energy(iter) = result.free_energy;
         
        total_const=total_const+size(ML,1);
        iter=iter+1;
    
    end
save(fullfile(output_folder,'imp_values.mat'),'num_cluster','ML_labeled','CL_labeled','ml_fullfiled_frac','cl_fullfiled_frac','free_energy');
    
end