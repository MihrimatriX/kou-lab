function initializeJS() {

    //custom scrollbar
        //for html
    jQuery("html").niceScroll({styler:"fb",cursorcolor:"#007AFF", cursorwidth: '6', cursorborderradius: '10px', background: '#F7F7F7', cursorborder: '', zindex: '1000'});
        //for sidebar
    jQuery("#sidebar").niceScroll({styler:"fb",cursorcolor:"#007AFF", cursorwidth: '3', cursorborderradius: '10px', background: '#F7F7F7', cursorborder: ''});
    // sidebar menu toggle
    jQuery(function() {
        function responsiveView() {
            var wSize = jQuery(window).width();
            if (wSize <= 768) {
                jQuery('#container').addClass('sidebar-close');
                jQuery('#sidebar > ul').hide();
            }

            if (wSize > 768) {
                jQuery('#container').removeClass('sidebar-close');
                jQuery('#sidebar > ul').show();
            }
        }
        jQuery(window).on('load', responsiveView);
        jQuery(window).on('resize', responsiveView);
    });

    jQuery('.toggle-nav').click(function () {
        if (jQuery('#sidebar > ul').is(":visible") === true) {
            jQuery('#main-content').css({
                'margin-left': '0px'
            });
            jQuery('#sidebar').css({
                'margin-left': '-180px'
            });
            jQuery('#sidebar > ul').hide();
            jQuery("#container").addClass("sidebar-closed");
        } else {
            jQuery('#main-content').css({
                'margin-left': '180px'
            });
            jQuery('#sidebar > ul').show();
            jQuery('#sidebar').css({
                'margin-left': '0'
            });
            jQuery("#container").removeClass("sidebar-closed");
        }
    });

}

jQuery(document).ready(function(){
    initializeJS();

    // aranabilir, sıralanabilir tablolar
    document.querySelectorAll('.veri-tablosu').forEach(function (tablo) {
        new DataTable(tablo);
    });

    // kitap açıklaması editörü; içerik form gönderilirken textarea'ya yazılır
    var alan = document.querySelector('textarea.ckeditor');
    if (alan && window.CKEDITOR) {
        var c = window.CKEDITOR;
        c.ClassicEditor.create({
            attachTo: alan,
            licenseKey: 'GPL',
            language: 'tr',
            translations: window.CKEDITOR_TRANSLATIONS ? [window.CKEDITOR_TRANSLATIONS] : [],
            plugins: [c.Essentials, c.Paragraph, c.Heading, c.Bold, c.Italic, c.Strikethrough, c.RemoveFormat, c.Link,
                c.List, c.Indent, c.IndentBlock, c.BlockQuote, c.Table, c.TableToolbar, c.HorizontalLine],
            toolbar: ['undo', 'redo', '|', 'heading', '|', 'bold', 'italic', 'strikethrough', 'removeFormat', '|', 'link', '|',
                'bulletedList', 'numberedList', 'outdent', 'indent', 'blockQuote', '|', 'insertTable', 'horizontalLine'],
            table: { contentToolbar: ['tableColumn', 'tableRow', 'mergeTableCells'] }
        }).catch(function (hata) {
            console.error(hata);
        });
    }
});
