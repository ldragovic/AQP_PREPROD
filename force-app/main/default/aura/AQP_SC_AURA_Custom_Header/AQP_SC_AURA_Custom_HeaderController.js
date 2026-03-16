({
    handleRecordUpdated : function(component, event, helper) {
        if (event.getParams().changeType === "LOADED") {
            var name = component.get("v.simpleRecord.Name") || "";
            var parts = name.split(" ");
            var init = "";
            for (var i = 0; i < parts.length && i < 2; i++) {
                init += parts[i].charAt(0).toUpperCase();
            }
            component.set("v.userInitials", init);
        }
    },
    toggleUserMenu : function(cmp) {
        cmp.set("v.isUserMenuOpen", !cmp.get("v.isUserMenuOpen"));
    },
    toggleSearch : function(cmp) {
        var open = !cmp.get("v.isSearchOpen");
        cmp.set("v.isSearchOpen", open);
        if (open) {
            window.setTimeout($A.getCallback(function() {
                var inp = cmp.find("searchInput") || cmp.find("searchInputMobile");
                if (inp) inp.getElement().focus();
            }), 300);
        }
    },
    toggleBurgerMenu : function(cmp) {
        cmp.set("v.isBurgerMenuOpen", !cmp.get("v.isBurgerMenuOpen"));
    },
    handleSearchChange : function(cmp, evt) {
        cmp.set("v.searchQuery", evt.getSource().get("v.value"));
    },
    /*handleSearchKeydown : function(cmp, evt) {
        if (evt.getParams().keyCode === 13) {
            var qry = encodeURIComponent(cmp.get("v.searchQuery") || "");
            window.location.href = "/SCPartner/s/global-search/" + qry;
        }
    },*/
    
    handleSearchKeydown: function (component, event, helper) {
            if (event.key === 'Enter') {
                const query = event.target.value.trim();
                if (!query) return;
                const encodedQuery = encodeURIComponent(query);
                const pathSegments = window.location.pathname.split('/');
                const communityName = pathSegments[1] || '';
                const fullUrl = `${window.location.origin}/${communityName}/s/global-search/${encodedQuery}`;
                window.location.href = fullUrl;
            }
        }

})