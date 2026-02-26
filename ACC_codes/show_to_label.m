function label = show_to_label(im1,x1,y1,x2,y2)
    t=tiledlayout(3,3,'TileSpacing','compact');
    t.Padding = 'none';
    t.TileSpacing = 'none';
    nexttile([3,2])
    imshow(im1);
    hold on;
    plot([x1, x2], [y1, y2],'r*-')
    hold on;
    rectangle('Position',[x1-500,y1-500,1000,1000],'EdgeColor', 'b','LineWidth', 2,'LineStyle','-')
    hold on;
    rectangle('Position',[x2-500,y2-500,1000,1000],'EdgeColor', 'g','LineWidth', 2,'LineStyle','-')
    nexttile
    imshow(imcrop(im1,[x1-500 y1-500 1000 1000]))
    hold on;
    plot(500,500,'r*');
    hold on;
    rectangle('Position',[1,1,1000,1000],'EdgeColor', 'b','LineWidth', 2,'LineStyle','-')
    nexttile
    imshow(imcrop(im1,[x2-500 y2-500 1000 1000]))
    hold on;
    plot(500,500,'r*');
    hold on;
    rectangle('Position',[1,1,1000,1000],'EdgeColor', 'g','LineWidth', 2,'LineStyle','-');
    label=input('Enter label 1: Must be linked, 0: Must not be linked, -1: Not sure');
end

