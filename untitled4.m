plot(ALM15time_all,log10(ALM15fun_all-fval),'-g','LineWidth',2);
    hold on;
    plot(IRAL11time_all,log10(IRAL11fun_all-fval),'-b','LineWidth',2);
    hold on;
    plot(IRAL3time_all,log10(IRAL3fun_all-fval),'-r','LineWidth',2);
    hold on;
    plot(ALM2time_all,log10(ALM2fun_all-fval),'-g','LineWidth',2);    
    hold off;
    legend( 'ALM-1.5','IRAL-1.1','IRAL-3' ,'ALM-3')
    ylabel('log10(fval)')
    xlabel('time (s)')
    title('Cameraman test');
    ax3 = gca;
    str3 = sprintf('Cameraman test.jpg');
    exportgraphics(ax3,str3);
