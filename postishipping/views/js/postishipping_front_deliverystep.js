(() => {
    "use strict";

    const OTHER_VALUE = 'other';
    const CUSTOM_ADDRESS_MIN_LENGTH = 3;
    const CUSTOM_ADDRESS_DEBOUNCE_MS = 1500;

    postishipping.isPrivatePickupPoint = function (element) {
        let pointType = '';
        if (element.tagName === 'SELECT') {
            let selectedOption = element.options[element.selectedIndex];
            pointType = selectedOption ? selectedOption.getAttribute('data-point-type') : '';
        } else {
            pointType = element.getAttribute('data-point-type') || '';
        }
        return pointType === 'PRIVATE_LOCKER';
    };

    postishipping.confirmPrivatePickupPoint = function (element, previousValue) {
        if (!postishipping.isPrivatePickupPoint(element)) {
            return true;
        }
        let confirmed = confirm(postishipping.privatePickupPointConfirm || 'The pickup point you have chosen is a private locker. You will need a PIN code to access it. Do you want to continue?');
        if (!confirmed) {
            if (element.tagName === 'SELECT') {
                element.value = previousValue || '';
            } else {
                element.checked = false;
            }
            return false;
        }
        return true;
    };

    postishipping.getSelectedValue = function (cid) {
        const list = $(`#postishipping-wrapper-${cid} div.postishipping-list`);
        const selectEl = list.find("select[data-postishipping-select]");
        if (selectEl.length) {
            return selectEl.val() || '';
        }
        return list.find("input[type=radio]:checked").val() || '';
    };

    postishipping.toggleCustomAddress = function (cid) {
        const wrapper = $(`#postishipping-wrapper-${cid}`);
        const noPoints = wrapper.find("[data-postishipping-no-points]").length > 0;
        const show = noPoints || postishipping.getSelectedValue(cid) === OTHER_VALUE;
        wrapper.find("[data-postishipping-custom]").toggle(show);
    };

    postishipping.initCustomAddress = function (cid) {
        const input = $(`#postishipping-wrapper-${cid} [data-postishipping-custom-input]`);
        let timer = null;

        const search = function () {
            clearTimeout(timer);
            const value = input.val().trim();
            if (value === postishipping.carriersConfig[cid].customAddress) {
                return;
            }
            if (value !== '' && value.length < CUSTOM_ADDRESS_MIN_LENGTH) {
                return;
            }
            postishipping.carriersConfig[cid].customAddress = value;
            postishipping.getPickupPoints(cid, value);
        };

        input
            .on("input", function () {
                clearTimeout(timer);
                timer = setTimeout(search, CUSTOM_ADDRESS_DEBOUNCE_MS);
            })
            .on("change", search);
    };

    postishipping.getPickupPoints = function (cid, customAddress) {
        const errorEl = $(`#postishipping-wrapper-${cid} div.postishipping.posti-errors`);
        const overlay = $(`#postishipping-wrapper-${cid} div.overlay`);
        $.ajax({
            url: postishipping.ajaxController,
            dataType: "json",
            data: {
                action: "getPickupPoints",
                address: customAddress || '',
                provider: postishipping.carriersConfig[cid].provider
            },
            beforeSend: function () {
                errorEl.slideUp(300);
                overlay.show();
            },
            success: function (response) {
                response.error
                    ? (errorEl.find("p").text(response.error), errorEl.slideDown(300))
                    : postishipping.showList(response.content, cid);
            },
            complete: function () {
                overlay.hide();
                postishipping.toggleCustomAddress(cid);
                postishipping.enableDisableConfirmBtn(cid);
            }
        })
    };
    postishipping.savePickupPointId = function (id, cid) {
        const errorEl = $(`#postishipping-wrapper-${cid} div.postishipping.posti-errors`);
        const overlay = $(`#postishipping-wrapper-${cid} div.overlay`);
        $.ajax({
            url: postishipping.ajaxController,
            dataType: "json",
            data: {
                action: "savePickupPointId",
                pickup_point_id: id,
                carrier_id: cid,
            },
            beforeSend: function () {
                errorEl.slideUp(300);
                overlay.show();
            },
            success: function (response) {
                response.error
                    ? (errorEl.find("p").text(response.error), errorEl.slideDown(300))
                    : "";
            },
            complete: function () {
                overlay.hide();
                postishipping.enableDisableConfirmBtn(cid);
            }
        })
    };
    postishipping.enableDisableConfirmBtn = function (event) {
        let cid = 'string' === typeof event ? event : '';
        if ('object' === typeof event) {
            cid = event?.data?.cid;
        }
        let confirmButton = $("button[name=confirmDeliveryOption]"),
            isDeliveryOption = 0 !== $("input#delivery_option_" + cid + ":checked").length,
            selectedValue = postishipping.getSelectedValue(cid),
            isPointChecked = selectedValue !== '' && selectedValue !== OTHER_VALUE;

        confirmButton.prop("disabled", isDeliveryOption && !isPointChecked).text(isDeliveryOption && !isPointChecked ? postishipping.selectPickupText : postishipping.continueText);
    };

    postishipping.initPointsWrapper = function (cid) {
        if (!postishipping.carriersConfig[cid]) {
            return;
        }
        if (!postishipping.carriersConfig[cid].initialized) {
            // Custom address saved in cart is restored when returning to this step
            const customAddress = postishipping.carriersConfig[cid].customAddress || '';
            postishipping.carriersConfig[cid].customAddress = customAddress;
            $(`#postishipping-wrapper-${cid} [data-postishipping-custom-input]`).val(customAddress);
            postishipping.initCustomAddress(cid);
            postishipping.getPickupPoints(cid, customAddress);
            postishipping.carriersConfig[cid].initialized = true;
        }
    };
    postishipping.showList = function (points, cid) {
        const listEl = document.querySelector(`#postishipping-wrapper-${cid} .postishipping-list`);
        listEl.innerHTML = points;
        // Track initial value of select for private locker revert
        let selectEl = listEl.querySelector('select[data-postishipping-select]');
        if (selectEl) {
            selectEl._prevValue = selectEl.value || '';
        }
    };
    postishipping.onPickupPointChange = function (cid, element, previousValue) {
        const value = element.value;
        if (value && value !== OTHER_VALUE) {
            if (!postishipping.confirmPrivatePickupPoint(element, previousValue)) {
                postishipping.toggleCustomAddress(cid);
                postishipping.enableDisableConfirmBtn(cid);
                return false;
            }
            postishipping.savePickupPointId(value, cid);
        }
        postishipping.toggleCustomAddress(cid);
        postishipping.enableDisableConfirmBtn(cid);
        return true;
    };
    postishipping.selectPickupPoint = function (event) {
        const cid = event.target.closest('.postishipping-list').dataset.postishippingCid;
        postishipping.onPickupPointChange(cid, event.target, null);
        return false; // prevent bubling
    };
    postishipping.selectPickupPointFromDropdown = function (event) {
        const cid = event.target.closest('.postishipping-list').dataset.postishippingCid;
        if (postishipping.onPickupPointChange(cid, event.target, event.target._prevValue || '')) {
            event.target._prevValue = event.target.value;
        }
        return false;
    };

    document.addEventListener("DOMContentLoaded", (function () {
        document.querySelectorAll("[data-postishipping-wrapper]").forEach(function (wrapper) {
            $(wrapper).find("div.postishipping-list")
                .on("change", "input[type=radio]", postishipping.selectPickupPoint)
                .on("change", "select[data-postishipping-select]", postishipping.selectPickupPointFromDropdown);
        });
        $("input[id^=delivery_option_]")
            .on("change", (function (e) {
                let cid = e.target.id.replace('delivery_option_', '');
                if (postishipping.carriersConfig.hasOwnProperty(cid)) {
                    postishipping.initPointsWrapper(cid);
                    postishipping.enableDisableConfirmBtn(cid);
                } else {
                    // Selected carrier is not a Posti pickup point carrier — restore confirm button
                    let confirmButton = $("button[name=confirmDeliveryOption]");
                    confirmButton.prop("disabled", false).text(postishipping.continueText);
                }
            }))
            .filter(":checked").trigger("change");
    }))
})();
