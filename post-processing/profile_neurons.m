function profile_neurons(classification_dir,output_folder)
  tic
  if ~exist(fullfile(output_folder,'profiling'), 'dir')
       mkdir(fullfile(output_folder,'profiling'))
  end
  neurons_morphological_centroids=readNPY(fullfile(classification_dir,'NeuN_centroids_new.npy'));
  neurons_morphological_features=readNPY(fullfile(classification_dir,'NeuN_features_new.npy'));
  %% nu feat order:nucleus_area,nucleus_convex_area nucleus_eccentricity,nucleus_orientation, 
  % nucleus_ major axis length,dist_outer, dist_inner, density
  %% other feat order:rder:nucleus_area,nucleus_convex_area nucleus_eccentricity,nucleus_orientation,
  % nucleus_ major axis length,soma_area, soma_convex_area,soma_eccentricity, some_orientation,
  % soma major axis length, cell_area, cell_convex_area,cell_eccentricity, cell_orientation, 
  % cell _major axis length, dist_outer, dist_inner, density
  xc=neurons_morphological_centroids(:,1);
  yc=neurons_morphological_centroids(:,2);
  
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
  
  ids_1=[];
  ids_23=[];
  ids_4=[];
  ids_5=[];
  ids_6=[];
  
  for i=1:size(xc,1)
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
      if  isfile(im4_filename)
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
  nucleus_area=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  nucleus_area_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %nucleus lengths
  feature_idx=5;
  nucleus_len=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  nucleus_len_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %nucleus eccentricities
  feature_idx=3;
  nucleus_ecc=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  nucleus_ecc_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %nucleus orientations
  feature_idx=4;
  nucleus_ori=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  nucleus_ori_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %soma areas
  feature_idx=6;
  soma_area=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  soma_area_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %soma lengths
  feature_idx=10;
  soma_len=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  soma_len_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %soma eccentricities
  feature_idx=8;
  soma_ecc=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  soma_ecc_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %soma orientations
  feature_idx=9;
  soma_ori=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  soma_ori_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %cortical depth
  feature_idx=16;
  depth=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  depth_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  %density
  feature_idx=18;
  density=[mean(neurons_morphological_features(ids_23,feature_idx)),mean(neurons_morphological_features(ids_4,feature_idx)),mean(neurons_morphological_features(ids_5,feature_idx)),mean(neurons_morphological_features(ids_6,feature_idx))];
  density_err=[std(neurons_morphological_features(ids_23,feature_idx))/sqrt_len_23,std(neurons_morphological_features(ids_4,feature_idx))/sqrt_len_4,std(neurons_morphological_features(ids_5,feature_idx))/sqrt_len_5,std(neurons_morphological_features(ids_6,feature_idx))/sqrt_len_6];
  
  layers= categorical({'Layer 2+3','Layer 4','Layer 5','Layer 6'});
   
  plot1=subplot(2,3,1);
  bar(layers,nucleus_area);
  hold on
  er=errorbar(layers,nucleus_area,nucleus_area_err,nucleus_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Area');
  ylim(plot1,[0 1300]);
  
  plot2=subplot(2,3,2);
  bar(layers,nucleus_len);
  hold on
  er=errorbar(layers,nucleus_len,nucleus_len_err,nucleus_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Diameter');
  ylim(plot2,[0 100]);
  
  plot3=subplot(2,3,3);
  bar(layers,nucleus_ori);
  hold on
  er=errorbar(layers,nucleus_ori,nucleus_ori_err,nucleus_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Orientation');
  ylim(plot3,[0 4]);
  
  plot4=subplot(2,3,4);
  bar(layers,soma_area);
  hold on
  er=errorbar(layers,soma_area,soma_area_err,soma_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Area');
  ylim(plot4,[0 1300]);
  
  plot5=subplot(2,3,5);
  bar(layers,soma_len);
  hold on
  er=errorbar(layers,soma_len,soma_len_err,soma_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Diameter');
  ylim(plot5,[0 100]);
  
  plot6=subplot(2,3,6);
  bar(layers,soma_ori);
  hold on
  er=errorbar(layers,soma_ori,soma_ori_err,soma_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Orientation');
  ylim(plot6,[0 4]);
  
  saveas(gcf,fullfile(output_folder,'profiling','neuron_profiling.png'));
  time_elapsed=toc;
  disp(strcat('CELL PROFILING DONE in : ',num2str(time_elapsed),' seconds'));
  
  
end

