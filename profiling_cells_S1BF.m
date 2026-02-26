function profiling_cells_S1BF(varargin)
  tic
  
    addpath(genpath('npy-matlab/'));
    defaultCLASSIFICATIONPath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\new\classification_table.csv';
    defaultMASKPath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\new\NeuN_new.png';
    defaultOUTPUTdir='..\new_results\results_S1_new_v3';
    defaultHEALTHY=0; % 0 for S1 and S2 and S3
    defaultREGIONMASKcoords='..\new_results\results_S1_new_v3\rect_coords.npy';
    
    p=inputParser;

    addParameter(p,'CLASSIFICATION_PATH',defaultCLASSIFICATIONPath,@ischar);
    addParameter(p,'MASK_PATH',defaultMASKPath,@ischar);
    addParameter(p,'OUTPUT_DIR',defaultOUTPUTdir,@ischar);
    addParameter(p,'HEALTHY',defaultHEALTHY,@isnumeric);
    addParameter(p,'REGIONMASK_COORDS',defaultREGIONMASKcoords,@ischar);
    
    parse(p,varargin{:});
    
    output_folder=p.Results.OUTPUT_DIR;
    classification_table=readtable(p.Results.CLASSIFICATION_PATH);
    
  if ~exist(fullfile(output_folder,'profiling'), 'dir')
       mkdir(fullfile(output_folder,'profiling'))
  end
  um_per_pixel=0.325;
  umsq_to_mmsq=1000*1000;
%     Transform area from px*px to um*um based on px/um ratio
%     :param area_pixel: area in pixel
%     :param um_per_pixel: px/um ratio
%     :return:
%     """
%     return area_pixel * (um_per_pixel**2)

  im=imread(p.Results.MASK_PATH);
  x1=1;y1=1;
  [y2,x2]=size(im);
  clear im;
  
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
  
  clear im;
  
  T=table;
  
  var_names={'Region_mask_name','NeuN_23_density','S100_23_density','IBA1_23_density','RECA1_23_density',...
          'NeuN_4_density','S100_4_density','IBA1_4_density','RECA1_4_density','NeuN_5_density',...
          'S100_5_density','IBA1_5_density','RECA1_5_density','NeuN_6_density','S100_6_density','IBA1_6_density','RECA1_6_density'};
      
%    var_names={'Region_mask_name','NeuN_23_density','S100_23_density','IBA1_23_density','RECA1_23_density',...
%           'PV_23_density','PCNA_23_density','Cal_23_density','Olig_23_density','NeuN_4_density',...
%           'S100_4_density','IBA1_4_density','RECA1_4_density','PV_4_density','PCNA_4_density',...
%           'Cal_4_density','Olig_4_density','NeuN_5_density','S100_5_density','IBA1_5_density',...
%           'RECA1_5_density','PV_5_density','PCNA_5_density','Cal_5_density','Olig_5_density',...
%           'NeuN_6_density','S100_6_density','IBA1_6_density','RECA1_6_density','PV_6_density',...
%           'PCNA_6_density','Cal_6_density','Olig_6_density'};
      
 for j=1:2
         if j==1
             region_mask_=region_mask_L;
         else
             region_mask_=region_mask_R;
         end
        [H,W]=size(region_mask_);
        min_y=min(H,y2);
        min_x=min(W,x2);
        
        classification_table_region=classification_table(classification_table.centroid_x<min_x,:);
        classification_table_region=classification_table_region(classification_table_region.centroid_y<min_y,:);
        
        xc=classification_table_region.centroid_x;
        yc=classification_table_region.centroid_y;
        
        % get all points in the region
        ids_region=[];
        for i=1:size(xc,1)
            if region_mask_(yc(i),xc(i))>0
                ids_region=[ids_region;i];
            end
        end
        
        classification_table_region=classification_table_region(ids_region,:);
        
      ids_1=[];
      ids_23=[];
      ids_4=[];
      ids_5=[];
      ids_6=[];
      
      xc=classification_table_region.centroid_x;
      yc=classification_table_region.centroid_y;
      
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
  
      %save centroids in each layer mask
      if ~exist(fullfile(output_folder,'pointpatterns'), 'dir')
        mkdir(fullfile(output_folder,'pointpatterns'))
      end
      
      if j==1
          side='L';
      else
          side='R';
      end
      
      writeNPY([xc(ids_23),yc(ids_23)],fullfile(output_folder,'pointpatterns',strcat('centroids_23_S1BF',side,'.npy')));
      writeNPY([xc(ids_4),yc(ids_4)],fullfile(output_folder,'pointpatterns',strcat('centroids_4_S1BF',side,'.npy')));
      writeNPY([xc(ids_5),yc(ids_5)],fullfile(output_folder,'pointpatterns',strcat('centroids_5_S1BF',side,'.npy')));
      writeNPY([xc(ids_6),yc(ids_6)],fullfile(output_folder,'pointpatterns',strcat('centroids_6_S1BF',side,'.npy')));
      
      %add if given a region how to do
      NeuN_23=classification_table_region.NeuN(ids_23);
      NeuN_4=classification_table_region.NeuN(ids_4);
      NeuN_5=classification_table_region.NeuN(ids_5);
      NeuN_6=classification_table_region.NeuN(ids_6);

      S100_23=classification_table_region.S100(ids_23);
      S100_4=classification_table_region.S100(ids_4);
      S100_5=classification_table_region.S100(ids_5);
      S100_6=classification_table_region.S100(ids_6);

      RECA1_23=classification_table_region.RECA1(ids_23);
      RECA1_4=classification_table_region.RECA1(ids_4);
      RECA1_5=classification_table_region.RECA1(ids_5);
      RECA1_6=classification_table_region.RECA1(ids_6);

      Olig2_23=classification_table_region.Olig2(ids_23);
      Olig2_4=classification_table_region.Olig2(ids_4);
      Olig2_5=classification_table_region.Olig2(ids_5);
      Olig2_6=classification_table_region.Olig2(ids_6);
      
%       PV_23=classification_table_region.Parvalbumin(ids_23);
%       PV_4=classification_table_region.Parvalbumin(ids_4);
%       PV_5=classification_table_region.Parvalbumin(ids_5);
%       PV_6=classification_table_region.Parvalbumin(ids_6);
%       
%       PCNA_23=classification_table_region.PCNA(ids_23);
%       PCNA_4=classification_table_region.PCNA(ids_4);
%       PCNA_5=classification_table_region.PCNA(ids_5);
%       PCNA_6=classification_table_region.PCNA(ids_6);
%       
%       Cal_23=classification_table_region.Calretinin(ids_23);
%       Cal_4=classification_table_region.Calretinin(ids_4);
%       Cal_5=classification_table_region.Calretinin(ids_5);
%       Cal_6=classification_table_region.Calretinin(ids_6);
      
    if p.Results.HEALTHY==0
        IBA1_23=classification_table_region.Iba1(ids_23);
        IBA1_4=classification_table_region.Iba1(ids_4);
        IBA1_5=classification_table_region.Iba1(ids_5);
        IBA1_6=classification_table_region.Iba1(ids_6);
    else
        IBA1_23=classification_table_region.IBA1(ids_23);
        IBA1_4=classification_table_region.IBA1(ids_4);
        IBA1_5=classification_table_region.IBA1(ids_5);
        IBA1_6=classification_table_region.IBA1(ids_6);
    end
 
    [r,c]=find(region_mask_>0);
    
    area_23=0;
    area_4=0;
    area_5=0;
    area_6=0;
    
    for i=1:size(r)
        if r(i)<y2 && c(i)<x2
            if layer23_mask(r(i),c(i))>0
                area_23=area_23+1;
            end
            if layer4_mask(r(i),c(i))>0
                area_4=area_4+1;
            end
            if layer5_mask(r(i),c(i))>0
                area_5=area_5+1;
            end
            if layer6_mask(r(i),c(i))>0
                area_6=area_6+1;
            end
        end
   end
   
    area_23=area_23*(um_per_pixel^2);
    area_4 =area_4 *(um_per_pixel^2);
    area_5 =area_5 *(um_per_pixel^2);
    area_6 =area_6 *(um_per_pixel^2);
        
  layer23_pop=umsq_to_mmsq*[sum(NeuN_23)/area_23, sum(S100_23)/area_23, sum(IBA1_23)/area_23, sum(RECA1_23)/area_23];%, sum(PV_23)/area_23, sum(PCNA_23)/area_23, sum(Cal_23)/area_23, sum(Olig2_23)/area_23];
  layer4_pop=umsq_to_mmsq*[sum(NeuN_4)/area_4, sum(S100_4)/area_4, sum(IBA1_4)/area_4, sum(RECA1_4)/area_4];%,sum(PV_4)/area_4, sum(PCNA_4)/area_4, sum(Cal_4)/area_4,  sum(Olig2_4)/area_4];
  layer5_pop=umsq_to_mmsq*[sum(NeuN_5)/area_5, sum(S100_5)/area_5, sum(IBA1_5)/area_5, sum(RECA1_5)/area_5];%, sum(PV_5)/area_5, sum(PCNA_5)/area_5, sum(Cal_5)/area_5, sum(Olig2_5)/area_5];
  layer6_pop=umsq_to_mmsq*[sum(NeuN_6)/area_6, sum(S100_6)/area_6, sum(IBA1_6)/area_6, sum(RECA1_6)/area_6];%, sum(PV_6)/area_6, sum(PCNA_6)/area_6, sum(Cal_6)/area_6, sum(Olig2_6)/area_6];

  
      
      umsq_to_mmsq=1000*1000;
      pop=vertcat(layer23_pop,layer4_pop,layer5_pop,layer6_pop);
      layers= categorical({'Layer 2+3','Layer 4','Layer 5','Layer 6'});
      clf;
%       if p.Results.HEALTHY==0
%           plot1=subplot(1,1,1);
%           bar(layers,pop,'BarWidth', 1);
%           ylim(plot1,[0,2500])
%           lgd=legend('NeuN','S100','IBA1','RECA1','Parvalbumin','PCNA','Calertinin','Olig2');
%           lgd.Location='northwest';
%           ylabel('Density (per mm^{2})');
%       else
          plot1=subplot(1,1,1);
          bar(layers,pop(:,1:4),'BarWidth', 1);
          ylim(plot1,[0,2500])
          lgd=legend('NeuN','S100','IBA1','RECA1');%,'Parvalbumin','PCNA','Calertinin');
          lgd.Location='northwest';
          ylabel('Density (per mm^{2})');
%       end
      saveas(gcf,fullfile(output_folder,'profiling',strcat('S1BF_',side,'_cell_profiling.png')));
      
%       tempT=table(string(strcat('S1BF_',side)), layer23_pop(1), layer23_pop(2), layer23_pop(3), layer23_pop(4), ...
%           layer23_pop(5), layer23_pop(6), layer23_pop(7), layer23_pop(8), layer4_pop(1), layer4_pop(2),...
%           layer4_pop(3), layer4_pop(4), layer4_pop(5), layer4_pop(6), layer4_pop(7), layer4_pop(8),...
%           layer5_pop(1), layer5_pop(2),layer5_pop(3), layer5_pop(4), layer5_pop(5),layer5_pop(6),...
%           layer5_pop(7), layer5_pop(8),layer6_pop(1),layer6_pop(2),layer6_pop(3), layer6_pop(4), ...
%           layer6_pop(5),layer6_pop(6),layer6_pop(7), layer6_pop(8),'VariableNames',var_names);
%       
      tempT=table(string(strcat('S1BF_',side)), layer23_pop(1), layer23_pop(2), layer23_pop(3), layer23_pop(4), ...
          layer4_pop(1), layer4_pop(2), layer4_pop(3), layer4_pop(4),layer5_pop(1), layer5_pop(2),...
          layer5_pop(3), layer5_pop(4),layer6_pop(1),layer6_pop(2),layer6_pop(3), layer6_pop(4),'VariableNames',var_names);
      
      T=[T;tempT];
      close all
      
  end

  writetable(T,fullfile(output_folder,'profiling','cell_profiling_S1BF.csv'));
  time_elapsed=toc;
  disp(strcat('CELL PROFILING DONE in : ',num2str(time_elapsed),' seconds'));
    
end

