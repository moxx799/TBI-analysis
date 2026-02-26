function profiling_cells(varargin)
  tic
    defaultCLASSIFICATIONPath='C:\Users\ee11b\Layer_Clustering\features\TBI\G2_Sham_Trained\G2_BR#22_HC_13L\new\classification_table.csv';
    defaultMASKPath='C:\Users\ee11b\Layer_Clustering\features\TBI\G2_Sham_Trained\G2_BR#22_HC_13L\new\NeuN_new.png';
    defaultOUTPUTdir='..\new_results\results_G2_BR#22_HC_13L_new_v3';
    defaultHEALTHY=1; % 0 for S1 and S2 and S3
    
    p=inputParser;

    addParameter(p,'CLASSIFICATION_PATH',defaultCLASSIFICATIONPath,@ischar);
    addParameter(p,'MASK_PATH',defaultMASKPath,@ischar);
    addParameter(p,'OUTPUT_DIR',defaultOUTPUTdir,@ischar);
    addParameter(p,'HEALTHY',defaultHEALTHY,@isnumeric);
    parse(p,varargin{:});
    
    output_folder=p.Results.OUTPUT_DIR;
    classification_table=readtable(p.Results.CLASSIFICATION_PATH);
    
  if ~exist(fullfile(output_folder,'profiling'), 'dir')
       mkdir(fullfile(output_folder,'profiling'))
  end
  um_per_pixel=0.325;
%     Transform area from px*px to um*um based on px/um ratio
%     :param area_pixel: area in pixel
%     :param um_per_pixel: px/um ratio
%     :return:
%     """
%     return area_pixel * (um_per_pixel**2)

  xc=classification_table.centroid_x;
  yc=classification_table.centroid_y;
  
%   x1=min(call(1,:));
%   x2=max(call(1,:));
%   
%   y1=min(call(2,:));
%   y2=max(call(2,:));
%   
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
  
  ids_1=[];
  ids_23=[];
  ids_4=[];
  ids_5=[];
  ids_6=[];
  
  for i=1:size(xc,1)
      if isfile(im1_filename)
          if yc(i)>=y1 && yc(i)<=y2 && xc(i)>=x1 && xc(i)<=x2
              if layer1_mask(yc(i),xc(i))>0
                  ids_1=[ids_1;i];
              end
          end
      end
      if isfile(im23_filename)
          if yc(i)>=y1 && yc(i)<=y2 && xc(i)>=x1 && xc(i)<=x2
              if layer23_mask(yc(i),xc(i))>0
                  ids_23=[ids_23;i];
              end
          end
      end
      if  isfile(im4_filename)
          if yc(i)>=y1 && yc(i)<=y2 && xc(i)>=x1 && xc(i)<=x2
              if layer4_mask(yc(i),xc(i))>0
                  ids_4=[ids_4;i];
              end
          end
      end
      if isfile(im5_filename)
          if yc(i)>=y1 && yc(i)<=y2 && xc(i)>=x1 && xc(i)<=x2
              if layer5_mask(yc(i),xc(i))>0
                  ids_5=[ids_5;i];
              end
          end
      end
      if isfile(im6_filename)
          if yc(i)>=y1 && yc(i)<=y2 && xc(i)>=x1 && xc(i)<=x2
              if layer6_mask(yc(i),xc(i))>0
                  ids_6=[ids_6;i];
              end
          end
      end
  end
  
  %add if given a region how to do
  NeuN_23=classification_table.NeuN(ids_23);
  NeuN_4=classification_table.NeuN(ids_4);
  NeuN_5=classification_table.NeuN(ids_5);
  NeuN_6=classification_table.NeuN(ids_6);
  
  S100_23=classification_table.S100(ids_23);
  S100_4=classification_table.S100(ids_4);
  S100_5=classification_table.S100(ids_5);
  S100_6=classification_table.S100(ids_6);
  
    if p.Results.HEALTHY==0
        IBA1_23=classification_table.Iba1(ids_23);
        IBA1_4=classification_table.Iba1(ids_4);
        IBA1_5=classification_table.Iba1(ids_5);
        IBA1_6=classification_table.Iba1(ids_6);
    else
        IBA1_23=classification_table.IBA1(ids_23);
        IBA1_4=classification_table.IBA1(ids_4);
        IBA1_5=classification_table.IBA1(ids_5);
        IBA1_6=classification_table.IBA1(ids_6);
    end
 
  
  RECA1_23=classification_table.RECA1(ids_23);
  RECA1_4=classification_table.RECA1(ids_4);
  RECA1_5=classification_table.RECA1(ids_5);
  RECA1_6=classification_table.RECA1(ids_6);
  
  Olig2_23=classification_table.Olig2(ids_23);
  Olig2_4=classification_table.Olig2(ids_4);
  Olig2_5=classification_table.Olig2(ids_5);
  Olig2_6=classification_table.Olig2(ids_6);
  
  area_23=sum(sum(layer23_mask>0))*(um_per_pixel^2);
  area_4=sum(sum(layer4_mask>0))*(um_per_pixel^2);
  area_5=sum(sum(layer5_mask>0))*(um_per_pixel^2);
  area_6=sum(sum(layer6_mask>0))*(um_per_pixel^2);
  
  layer23_pop=[sum(NeuN_23)/area_23, sum(S100_23)/area_23, sum(IBA1_23)/area_23, sum(RECA1_23)/area_23, sum(Olig2_23)/area_23];
  layer4_pop=[sum(NeuN_4)/area_4, sum(S100_4)/area_4, sum(IBA1_4)/area_4, sum(RECA1_4)/area_4, sum(Olig2_4)/area_4];
  layer5_pop=[sum(NeuN_5)/area_5, sum(S100_5)/area_5, sum(IBA1_5)/area_5, sum(RECA1_5)/area_5, sum(Olig2_5)/area_5];
  layer6_pop=[sum(NeuN_6)/area_6, sum(S100_6)/area_6, sum(IBA1_6)/area_6, sum(RECA1_6)/area_6, sum(Olig2_6)/area_6];
  
  umsq_to_mmsq=1000*1000;
  pop=vertcat(umsq_to_mmsq*layer23_pop,umsq_to_mmsq*layer4_pop,umsq_to_mmsq*layer5_pop,umsq_to_mmsq*layer6_pop);
  layers= categorical({'Layer 2+3','Layer 4','Layer 5','Layer 6'});
  clf;
  if p.Results.HEALTHY==0
      plot1=subplot(1,1,1);
      bar(layers,pop);
      ylim(plot1,[0,2000])
      lgd=legend('NeuN','S100','IBA1','RECA1','Olig2');
      lgd.Location='northwest';
      ylabel('Density (per mm^{2})');
  else
      plot1=subplot(1,1,1);
      bar(layers,pop(:,1:4));
      ylim(plot1,[0,2000])
      lgd=legend('NeuN','S100','IBA1','RECA1');
      lgd.Location='northwest';
      ylabel('Density (per mm^{2})');
  end
  saveas(gcf,fullfile(output_folder,'profiling','full_brain_cell_profiling.png'));
  time_elapsed=toc;
  disp(strcat('CELL PROFILING DONE in : ',num2str(time_elapsed),' seconds'));
    
end

