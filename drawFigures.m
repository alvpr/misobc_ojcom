function drawFigures(d,folder)
%DRAWFIGURES Render a result structure returned by reproduce.
arguments
    d (1,1) struct
    folder (1,1) string = ""
end
if folder ~= "" && ~isfolder(folder)
    mkdir(folder)
end
alpha = "  \alpha = "+["0.25" "0.5" "1" "\infty"];
users = ["  U1" "  U2"];
st = ["ST-RSMA" "ST-NOMA" "ST-OT"];
comparison = [st "[24] approximation"];
byUser = @(s) reshape(s(:).'+users.',1,[]);
labels9 = reshape(["SDMA" "NOMA"]+alpha([4 2]).',1,[]);
for number = 2:10
    tiles = [3 2 1 3 1 1 2 2 1];
    count = tiles(number-1);
    fig = figure('Name',sprintf('Figure %d',number),'NumberTitle','off', ...
        'Color','w','Visible','off','Position',[40 80 477*count+105 550]);
    tiledlayout(fig,1,count,'TileSpacing','compact','Padding','compact');
    switch number
        case 2
            grids = ["4-QAM + 4-QAM" "16-QAM + 4-QAM" "16-QAM + 16-QAM"];
            for k = 1:3
                letter = extractBetween("abc",k,k);
                panel(d.a,d.("f2"+letter),"("+letter+")  "+grids(k), ...
                    ["d_1" "d_2" "d"],"Distance",1:3)
            end
        case 3
            panel(d.snr,d.f3a,"(a)  Symbol errors,  N = 2, R = 8",comparison,"SER",1:4)
            panel(d.snr,d.f3b,"(b)  Bit errors,  N = 2, R = 8",comparison,"BER",1:4)
        case 4
            panel(d.snr,d.f4,"N = 2, R = 8,  \sigma_1^2 = 1,  \sigma_2^2 = 0.1", ...
                byUser(st),"SER",repelem(1:3,2))
        case 5
            panel(d.snr,d.f5a,"(a)  SDMA,  N = 4, R = 8",["SDMA"+alpha "z_d approx."+alpha(1:3)], ...
                "SER",[ones(1,4) 2 2 2])
            panel(d.snr,d.f5b,"(b)  RSMA,  N = 4, R = 8",["RSMA"+alpha "z_d approx."+alpha(1:3)], ...
                "SER",[ones(1,4) 2 2 2])
            panel(d.snr,d.f5c,"(c)  \alpha = 0.5","P_d / P = "+["0" "0.05" "0.1" "0.25" "0.5"], ...
                "Effective SNR (dB)",1:5)
        case {6,7}
            if number==6
                labels = ["Selected a"+alpha "Fixed a"+alpha];
                heading = "RSMA power allocation,  N = 4, R = 8";
            else
                labels = ["SDMA"+alpha "RSMA"+alpha];
                heading = "SDMA and RSMA,  N = 4, R = 8";
            end
            panel(d.snr,d.("f"+number),heading,labels,"SER",repelem(1:2,4))
        case 8
            rev = flip(alpha);
            panel(d.snr,d.f8a,"(a)  N = 2, R = 6", ...
                ["ST-RSMA" "Selected a"+rev "Fixed a"+rev],"SER",[1 repelem(2:3,4)])
            panel(d.snr,d.f8b,"(b)  N = 4, R = 8 unless indicated", ...
                ["ST-RSMA" "ST-RSMA, R = 4" "RSMA"+rev],"SER",[1 2 3 3 3 3])
        case 9
            names = byUser([labels9 "ST-NOMA"]);
            panel(d.snr,d.f9a,"(a)  N = 2, R = 4",names,"SER",repelem(1:5,2))
            panel(d.snr,d.f9b,"(b)  N = 4, R = 8",names,"SER",repelem(1:5,2))
        case 10
            panel(d.snr(1:16),d.f10(:,1:16),"N = 4, R = 4",st,"SER",1:3)
    end
    if folder == ""
        fig.Visible = 'on';
    else
        base = fullfile(folder,sprintf('figure%02d',number));
        exportgraphics(fig,base+".pdf",'ContentType','vector','BackgroundColor','white')
        exportgraphics(fig,base+".png",'Resolution',160,'BackgroundColor','white')
        close(fig)
    end
end
end

function panel(x,y,heading,names,metric,groups)
ax = nexttile;
hold(ax,'on')
palette = [0.09 0.16 0.24;0.80 0.24 0.11;0 0.40 0.72;0.55 0.26 0.65;0 0.52 0.40];
markers = 'ov^sd';
if metric=="SER" || metric=="BER"
    ax.YScale = 'log';
    ylim([1e-4 1])
    if contains(heading,"\sigma_2")
        ylim([1e-3 1])
    end
    y(y<=0) = NaN;
elseif metric=="Effective SNR (dB)"
    ylim([0 40])
end
for j = 1:numel(names)
    index = nnz(groups(1:j)==groups(j));
    if contains(names(j),"\alpha") && ~contains(names(j)," U")
        index = 1+contains(names(j),"= 0.5")+2*contains(names(j),"= 1")+3*contains(names(j),"\infty");
    elseif numel(unique(groups))==numel(groups)
        index = j;
    end
    styles = ["-" "--" "-." ":" "-"];
    plot(ax,x,y(j,:),styles(groups(j)),'Marker',markers(index),'Color',palette(groups(j),:), ...
        'LineWidth',1.25,'MarkerSize',4.5,'DisplayName',names(j))
end
grid(ax,'on')
ax.FontSize = 11;
xlim([x(1) x(end)])
xlabel('SNR (dB)')
if metric=="Distance"
    xlabel('Power allocation factor a')
end
ylabel(metric)
title(heading)
legend(ax,'Location','southoutside','NumColumns',2,'FontSize',10,'Box','off')
end
