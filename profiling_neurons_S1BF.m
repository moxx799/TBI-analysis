function  profiling_neurons_S1BF(varargin)

    addpath(genpath('npy-matlab/'));
    defaultFeaturePath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\new\NeuN_features_new_v3.npy';
    defaultCentroidPath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\new\NeuN_centroids_new_v3.npy';
    defaultMASKPath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\new\NeuN_new.png';
    defaultOUTPUTdir='..\new_results\results_S1_new_v3';
    defaultHEALTHY=0; % 0 for S1 and S2 and S3
    defaultREGIONMASKcoords='..\new_results\results_S1_new_v3\rect_coords.npy';
    
    p=inputParser;

    addParameter(p,'Features_PATH',defaultFeaturePath,@ischar);
    addParameter(p,'Centroids_PATH',defaultCentroidPath,@ischar);
    addParameter(p,'MASK_PATH',defaultMASKPath,@ischar);
    addParameter(p,'OUTPUT_DIR',defaultOUTPUTdir,@ischar);
    addParameter(p,'HEALTHY',defaultHEALTHY,@isnumeric);
    addParameter(p,'REGIONMASK_COORDS',defaultREGIONMASKcoords,@ischar);
    
    parse(p,varargin{:});
    
    umsq_to_mmsq=1000*1000;
     um_per_pixel=0.325;
     
     im=imread(p.Results.MASK_PATH);
      x1=1;y1=1;
      [y2,x2]=size(im);
      clear im;
    %% GET FEATURES AND CENTROIDS and cortical depth
    rand('seed',0); randn('seed',0);
    neurons_morphological_centroids=readNPY(p.Results.Centroids_PATH);
    neurons_morphological_features=readNPY(p.Results.Features_PATH);
    %cortical_id=4;
    
    xc=neurons_morphological_centroids(:,1);
    yc=neurons_morphological_centroids(:,2);
    
    output_folder=p.Results.OUTPUT_DIR;
    
    tic
    if ~exist(fullfile(output_folder,'profiling'), 'dir')
       mkdir(fullfile(output_folder,'profiling'))
    end
  
  %% nu feat order:nucleus_area,nucleus_convex_area nucleus_eccentricity,nucleus_orientation, 
  % nucleus_ major axis length,dist_outer, dist_inner, density
  %% other feat order:rder:nucleus_area,nucleus_convex_area nucleus_eccentricity,nucleus_orientation,
  % nucleus_ major axis length,soma_area, soma_convex_area,soma_eccentricity, some_orientation,
  % soma major axis length, cell_area, cell_convex_area,cell_eccentricity, cell_orientation, 
  % cell _major axis length, dist_outer, dist_inner, density

  
  %% LOAD LAYER MASKS
  
  im1_filename=fullfile(output_folder,'hulls','hull_layer1.png');
  im23_filename=fullfile(output_folder,'hulls','hull_layer23.png');
  im4_filename=fullfile(output_folder,'hulls','hull_layer4.png');
  im5_filename=fullfile(output_folder,'hulls','hull_layer5.png');
  im6_filename=fullfile(output_folder,'hulls','hull_layer6.png');
  
  if isfile(im1_filename)
    layer1_mask=imread(im1_filename);
  end
  
  if isfile(im23_filename)
    layer23_mask=imread(im23_filename);
  end
  
  if isfile(im4_filename)
    layer4_mask=imread(im4_filename);
  end
  
  if isfile(im5_filename)
    layer5_mask=imread(im5_filename);
  end
  
  if isfile(im6_filename)
    layer6_mask=imread(im6_filename);
  end
  
  region_L_coords=readNPY(p.Results.REGIONMASK_COORDS);
  region_R_coords=[x2-region_L_coords(1)-region_L_coords(3),region_L_coords(2),region_L_coords(3),region_L_coords(4)];
   
  im=zeros(y2,x2);
  region_mask_L=im;
  region_mask_L(region_L_coords(2):region_L_coords(2)+region_L_coords(4),region_L_coords(1):region_L_coords(1)+region_L_coords(3))=1;
  
  region_mask_R=im;
  region_mask_R(region_R_coords(2):region_R_coords(2)+region_R_coords(4),region_R_coords(1):region_R_coords(1)+region_R_coords(3))=1;
  
  region_mask_names=[];
  
  region_nucleus_ar_mean=[];
  region_nucleus_dia_mean=[];
  region_nucleus_or_mean=[];
  region_cortical_depth_mean=[];
  
  region_soma_ar_mean=[];
  region_soma_dia_mean=[];
  region_soma_or_mean=[];
  region_packing_density_mean=[];
  
  region_nucleus_ar_err=[];
  region_nucleus_dia_err=[];
  region_nucleus_or_err=[];
  region_cortical_depth_err=[];
  
  region_soma_ar_err=[];
  region_soma_dia_err=[];
  region_soma_or_err=[];
  region_packing_density_err=[];
  
    for j=1:2
         if j==1
             region_mask_=region_mask_L;
         else
             region_mask_=region_mask_R;
         end
                 
       if j==1
          side='L';
      else
          side='R';
      end
        [H,W]=size(region_mask_);
        min_y=min(H,y2);
        min_x=min(W,x2);
        
        region_features=neurons_morphological_features(neurons_morphological_centroids(:,1)<x2,:);
        region_centroids=neurons_morphological_centroids(neurons_morphological_centroids(:,1)<x2,:);

        region_features=region_features(region_centroids(:,2)<y2,:);
        region_centroids=region_centroids(region_centroids(:,2)<y2,:);
        
        xc=region_centroids(:,1);
        yc=region_centroids(:,2);
        
         % get all points in the region
        ids_region=[];
        for i=1:size(xc,1)
            if region_mask_(yc(i),xc(i))>0
                ids_region=[ids_region;i];
            end
        end
        
        region_features=region_features(ids_region,:);
        region_centroids=region_centroids(ids_region,:);
        
        xc=region_centroids(:,1);
        yc=region_centroids(:,2);
        
        ids_1=[];
      ids_23=[];
      ids_4=[];
      ids_5=[];
      ids_6=[];
      
        for i=1:size(xc)
          if isfile(im1_filename)
              if layer1_mask(yc(i),xc(i))>0
                  ids_1=[ids_1;i];
              end
          end
          if isfile(im23_filename)
              if layer23_mask(yc(i),xc(i))>0
                  ids_23=[ids_23;i];
              end
          end
          if isfile(im4_filename)
              if layer4_mask(yc(i),xc(i))>0
                  ids_4=[ids_4;i];
              end
          end
          if isfile(im5_filename)
              if layer5_mask(yc(i),xc(i))>0
                  ids_5=[ids_5;i];
              end
          end
          if isfile(im6_filename)
              if layer6_mask(yc(i),xc(i))>0
                  ids_6=[ids_6;i];
              end
          end
      end
  
  
          %Plot nucleus area (1), nuclues length (5), nucleus eccentricity (3), nuclues orientation (4)
          % soma_area (6), soma_length (10), soma eccentricity (8), soma orientation(9),
          %cortical depth (16), and density (18)
          % plotting std dev and mean
          %nucleus areas
          sqrt_len_23=sqrt(length(ids_23));
          sqrt_len_4=sqrt(length(ids_4));
          sqrt_len_5=sqrt(length(ids_5));
          sqrt_len_6=sqrt(length(ids_6));


          feature_idx=1;
          nucleus_area=[mean((um_per_pixel^2)*region_features(ids_23,feature_idx)),mean((um_per_pixel^2)*region_features(ids_4,feature_idx)),mean((um_per_pixel^2)*region_features(ids_5,feature_idx)),mean((um_per_pixel^2)*region_features(ids_6,feature_idx))];
          nucleus_area_err=[std((um_per_pixel^2)*region_features(ids_23,feature_idx))/sqrt_len_23,std((um_per_pixel^2)*region_features(ids_4,feature_idx))/sqrt_len_4,std((um_per_pixel^2)*region_features(ids_5,feature_idx))/sqrt_len_5,std((um_per_pixel^2)*region_features(ids_6,feature_idx))/sqrt_len_6];

          region_nucleus_ar_mean=[region_nucleus_ar_mean;nucleus_area];
          region_nucleus_ar_err=[region_nucleus_ar_err;nucleus_area_err];
          
          %nucleus lengths
          feature_idx=4;
          nucleus_len=(um_per_pixel)*[mean(region_features(ids_23,feature_idx)),mean(region_features(ids_4,feature_idx)),mean(region_features(ids_5,feature_idx)),mean(region_features(ids_6,feature_idx))];
          nucleus_len_err=(um_per_pixel)*[std(region_features(ids_23,feature_idx))/sqrt_len_23,std(region_features(ids_4,feature_idx))/sqrt_len_4,std(region_features(ids_5,feature_idx))/sqrt_len_5,std(region_features(ids_6,feature_idx))/sqrt_len_6];

          region_nucleus_dia_mean=[region_nucleus_dia_mean;nucleus_len];
          region_nucleus_dia_err=[region_nucleus_dia_err;nucleus_len_err];
        
          %nucleus orientations
          feature_idx=3;
          nucleus_orientations_raw=region_features(:,feature_idx);
          nucleus_orientations_raw(nucleus_orientations_raw<0)=90+nucleus_orientations_raw(nucleus_orientations_raw<0);

          nucleus_ori=[mean(nucleus_orientations_raw(ids_23)),mean(nucleus_orientations_raw(ids_4)),mean(nucleus_orientations_raw(ids_5)),mean(nucleus_orientations_raw(ids_6))];
          nucleus_ori_err=[std(nucleus_orientations_raw(ids_23))/sqrt_len_23,std(nucleus_orientations_raw(ids_4))/sqrt_len_4,std(nucleus_orientations_raw(ids_5))/sqrt_len_5,std(nucleus_orientations_raw(ids_6))/sqrt_len_6];

          region_nucleus_or_mean=[region_nucleus_or_mean;nucleus_ori];
          region_nucleus_or_err=[region_nucleus_or_err;nucleus_ori_err];
          
          %soma areas
          feature_idx=5;
          soma_area=(um_per_pixel^2)*[mean(region_features(ids_23,feature_idx)),mean(region_features(ids_4,feature_idx)),mean(region_features(ids_5,feature_idx)),mean(region_features(ids_6,feature_idx))];
          soma_area_err=(um_per_pixel^2)*[std(region_features(ids_23,feature_idx))/sqrt_len_23,std(region_features(ids_4,feature_idx))/sqrt_len_4,std(region_features(ids_5,feature_idx))/sqrt_len_5,std(region_features(ids_6,feature_idx))/sqrt_len_6];

          region_soma_ar_mean=[region_soma_ar_mean;soma_area];
          region_soma_ar_err=[region_soma_ar_err;soma_area_err];
          
          %soma lengths
          feature_idx=8;
          soma_len=(um_per_pixel)*[mean(region_features(ids_23,feature_idx)),mean(region_features(ids_4,feature_idx)),mean(region_features(ids_5,feature_idx)),mean(region_features(ids_6,feature_idx))];
          soma_len_err=(um_per_pixel)*[std(region_features(ids_23,feature_idx))/sqrt_len_23,std(region_features(ids_4,feature_idx))/sqrt_len_4,std(region_features(ids_5,feature_idx))/sqrt_len_5,std(region_features(ids_6,feature_idx))/sqrt_len_6];

          region_soma_dia_mean=[region_soma_dia_mean;soma_len];
          region_soma_dia_err=[region_soma_dia_err;soma_len_err];
          
          %soma orientations
          feature_idx=7;
          soma_orientations_raw=region_features(:,feature_idx);
          soma_orientations_raw(soma_orientations_raw<0)=90+soma_orientations_raw(soma_orientations_raw<0);

          soma_ori=[mean(soma_orientations_raw(ids_23)),mean(soma_orientations_raw(ids_4)),mean(soma_orientations_raw(ids_5)),mean(soma_orientations_raw(ids_6))];
          soma_ori_err=[std(soma_orientations_raw(ids_23))/sqrt_len_23,std(soma_orientations_raw(ids_4))/sqrt_len_4,std(soma_orientations_raw(ids_5))/sqrt_len_5,std(soma_orientations_raw(ids_6))/sqrt_len_6];

          region_soma_or_mean=[region_soma_or_mean;soma_ori];
          region_soma_or_err=[region_soma_or_err;soma_ori_err];
          
          %cortical depth
          feature_idx=9;
          depth=(um_per_pixel)*[mean(region_features(ids_23,feature_idx)),mean(region_features(ids_4,feature_idx)),mean(region_features(ids_5,feature_idx)),mean(region_features(ids_6,feature_idx))];
          depth_err=(um_per_pixel)*[std(region_features(ids_23,feature_idx))/sqrt_len_23,std(region_features(ids_4,feature_idx))/sqrt_len_4,std(region_features(ids_5,feature_idx))/sqrt_len_5,std(region_features(ids_6,feature_idx))/sqrt_len_6];

          region_cortical_depth_mean=[region_cortical_depth_mean;depth];
          region_cortical_depth_err=[region_cortical_depth_err;depth_err];
          
          %density
          feature_idx=11;
          density=[mean(region_features(ids_23,feature_idx)),mean(region_features(ids_4,feature_idx)),mean(region_features(ids_5,feature_idx)),mean(region_features(ids_6,feature_idx))];
          density_err=[std(region_features(ids_23,feature_idx))/sqrt_len_23,std(region_features(ids_4,feature_idx))/sqrt_len_4,std(region_features(ids_5,feature_idx))/sqrt_len_5,std(region_features(ids_6,feature_idx))/sqrt_len_6];

          region_packing_density_mean=[region_packing_density_mean;density];
          region_packing_density_err=[region_packing_density_err;density_err];
                   
          layers= categorical({'Layer 2+3','Layer 4','Layer 5','Layer 6'});

          plot1=subplot(2,4,1);
          bar(layers,nucleus_area);
          hold on
          er=errorbar(layers,nucleus_area,nucleus_area_err,nucleus_area_err);
          er.Color = [0 0 0];                            
          er.LineStyle = 'none'; 
          title('Nucleus Area');
          ylim(plot1,[0 300]);

          plot2=subplot(2,4,2);
          bar(layers,nucleus_len);
          hold on
          er=errorbar(layers,nucleus_len,nucleus_len_err,nucleus_len_err);
          er.Color = [0 0 0];                            
          er.LineStyle = 'none'; 
          title('Nucleus Diameter');
          ylim(plot2,[0 40]);

          plot3=subplot(2,4,3);
          bar(layers,nucleus_ori);
          hold on
          er=errorbar(layers,nucleus_ori,nucleus_ori_err,nucleus_ori_err);
          er.Color = [0 0 0];                            
          er.LineStyle = 'none'; 
          title('Nucleus Orientation');
          ylim(plot3,[0 90]);

          plot7=subplot(2,4,4);
          bar(layers,depth);
          hold on
          er=errorbar(layers,depth,depth_err,depth_err);
          er.Color = [0 0 0];                            
          er.LineStyle = 'none'; 
          title('Cortical Depth');
          ylim(plot7,[0 5000]);

          plot4=subplot(2,4,5);
          bar(layers,soma_area);
          hold on
          er=errorbar(layers,soma_area,soma_area_err,soma_area_err);
          er.Color = [0 0 0];                            
          er.LineStyle = 'none'; 
          title('Soma Area');
          ylim(plot4,[0 300]);

          plot5=subplot(2,4,6);
          bar(layers,soma_len);
          hold on
          er=errorbar(layers,soma_len,soma_len_err,soma_len_err);
          er.Color = [0 0 0];                            
          er.LineStyle = 'none'; 
          title('Soma Diameter');
          ylim(plot5,[0 40]);

          plot6=subplot(2,4,7);
          bar(layers,soma_ori);
          hold on
          er=errorbar(layers,soma_ori,soma_ori_err,soma_ori_err);
          er.Color = [0 0 0];                            
          er.LineStyle = 'none'; 
          title('Soma Orientation');
          ylim(plot6,[0 90]);

          plot8=subplot(2,4,8);
          bar(layers,density);
          hold on
          er=errorbar(layers,density,density_err,density_err);
          er.Color = [0 0 0];                            
          er.LineStyle = 'none'; 
          title('Packing density');
          ylim(plot8,[0 200]);

          saveas(gcf,fullfile(output_folder,'profiling',strcat('S1BF_',side,'_neuron_profiling.png')));
          close all
          region_mask_names=[region_mask_names;strcat('S1BF_',side)];
    end
   
 names={'Mask_Name','Nucleus_Mean_Area', 'Nucleus_Mean_Diameter', 'Nucleus_Mean_Orientation',...
     'Mean_Cortical_Depth', 'Soma_Mean_Area', 'Soma_Mean_Diameter', 'Soma_Mean_Orientation',...
     'Mean_Packing_Density', 'Nucleus_StdErr_Area', 'Nucleus_StdErr_Diameter', 'Nucleus_StdErr_Orientation',...
     'StdErr_Cortical_Depth', 'Soma_StdErr_Area', 'Soma_StdErr_Diameter', 'Soma_StdErr_Orientation',...
     'StdErr_Packing_Density'};
 

 T_23 = table(region_mask_names,region_nucleus_ar_mean(:,1),region_nucleus_dia_mean(:,1),...
     region_nucleus_or_mean(:,1),region_cortical_depth_mean(:,1),region_soma_ar_mean(:,1),...
     region_soma_dia_mean(:,1),region_soma_or_mean(:,1),region_packing_density_mean(:,1),...
     region_nucleus_ar_err(:,1),region_nucleus_dia_err(:,1),...
     region_nucleus_or_err(:,1),region_cortical_depth_err(:,1),region_soma_ar_err(:,1),...
     region_soma_dia_err(:,1),region_soma_or_err(:,1),region_packing_density_err(:,1),'VariableNames',names);
     
  T_4 = table(region_mask_names,region_nucleus_ar_mean(:,2),region_nucleus_dia_mean(:,2),...
     region_nucleus_or_mean(:,2),region_cortical_depth_mean(:,2),region_soma_ar_mean(:,2),...
     region_soma_dia_mean(:,2),region_soma_or_mean(:,2),region_packing_density_mean(:,2),...
     region_nucleus_ar_err(:,2),region_nucleus_dia_err(:,2),...
     region_nucleus_or_err(:,2),region_cortical_depth_err(:,2),region_soma_ar_err(:,2),...
     region_soma_dia_err(:,2),region_soma_or_err(:,2),region_packing_density_err(:,2),'VariableNames',names);
 
 T_5 = table(region_mask_names,region_nucleus_ar_mean(:,3),region_nucleus_dia_mean(:,3),...
     region_nucleus_or_mean(:,3),region_cortical_depth_mean(:,3),region_soma_ar_mean(:,3),...
     region_soma_dia_mean(:,3),region_soma_or_mean(:,3),region_packing_density_mean(:,3),...
     region_nucleus_ar_err(:,3),region_nucleus_dia_err(:,3),...
     region_nucleus_or_err(:,3),region_cortical_depth_err(:,3),region_soma_ar_err(:,3),...
     region_soma_dia_err(:,3),region_soma_or_err(:,3),region_packing_density_err(:,3),'VariableNames',names);
 
 T_6 = table(region_mask_names,region_nucleus_ar_mean(:,4),region_nucleus_dia_mean(:,4),...
     region_nucleus_or_mean(:,4),region_cortical_depth_mean(:,4),region_soma_ar_mean(:,4),...
     region_soma_dia_mean(:,4),region_soma_or_mean(:,4),region_packing_density_mean(:,4),...
     region_nucleus_ar_err(:,4),region_nucleus_dia_err(:,4),...
     region_nucleus_or_err(:,4),region_cortical_depth_err(:,4),region_soma_ar_err(:,4),...
     region_soma_dia_err(:,4),region_soma_or_err(:,4),region_packing_density_err(:,4),'VariableNames',names);
 
  writetable(T_23,fullfile(output_folder,'profiling','neuron_profiling_layer23.csv'));
  writetable(T_4,fullfile(output_folder,'profiling','neuron_profiling_layer4.csv'));
  writetable(T_5,fullfile(output_folder,'profiling','neuron_profiling_layer5.csv'));
  writetable(T_6,fullfile(output_folder,'profiling','neuron_profiling_layer6.csv'));
  
  time_elapsed=toc;
  disp(strcat('NEURONAL PROFILING DONE in : ',num2str(time_elapsed),' seconds'));
          
  close all
end



