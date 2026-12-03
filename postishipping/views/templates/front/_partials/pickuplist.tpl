{* When list is built from custom pickup address, "Other" stays selected so the custom address field remains visible *}
{$selectedId = null}
{if !$isCustomSearch && $selectedPP}
    {$selectedId = $selectedPP.pickup_point_id}
{/if}
{$showSelectedOutside = (!$isCustomSearch && !$foundSelectedInList && $selectedPP)}
{$hasOptions = (count($pickupList) > 0 || $showSelectedOutside)}

{if !$hasOptions}
    <div class="bg-danger p-1" data-postishipping-no-points>
        <span class="text-white">{l s='Unfortunately there are no pickup points available, try searching different address' d='Modules.Postishipping.Front'}</span>
    </div>
{elseif $showType === 'menu'}
    <select class="form-control postishipping-pickup-select" name="selected_pickup_point_{$idReference}" data-postishipping-select>
        <option value="" {if !$selectedId && !$isCustomSearch}selected="selected"{/if}>-- {l s='Select a Pickup Point' d='Modules.Postishipping.Front'} --</option>
        {if $showSelectedOutside}
            <option value="{$selectedPP.pickup_point_id|escape:'html':'UTF-8'}" selected="selected">{$selectedPP.name|escape:'html':'UTF-8'}: {$selectedPP.street_address|escape:'html':'UTF-8'}, {$selectedPP.postcode|escape:'html':'UTF-8'}, {$selectedPP.city|escape:'html':'UTF-8'}</option>
        {/if}
        {foreach $pickupList as $pickup}
            <option value="{$pickup->pickup_point_id|escape:'html':'UTF-8'}" data-point-type="{$pickup->point_type|default:''|escape:'html':'UTF-8'}" {if $selectedId && $pickup->pickup_point_id == $selectedId}selected="selected"{/if}>{$pickup->name|escape:'html':'UTF-8'}: {$pickup->street_address|escape:'html':'UTF-8'}, {$pickup->postcode|escape:'html':'UTF-8'}, {$pickup->city|escape:'html':'UTF-8'}</option>
        {/foreach}
        {if $allowCustomAddress}
            <option value="other" {if $isCustomSearch}selected="selected"{/if}>{l s='Other' d='Modules.Postishipping.Front'}</option>
        {/if}
    </select>
{else}
    {if $showSelectedOutside}
        <div class="card postishipping-pickup mb-0 pb-0 pr-0 pl-0 selected">
            <div class="posti-radio-wrapper clearfix">
                {$elementId = "posti_`$selectedPP.pickup_point_id`_`$uniqueIdSuffix`"}
                <input type="radio" name="selected_pickup_point_{$idReference}" id="{$elementId}" class="posti-radio" value="{$selectedPP.pickup_point_id|escape:'html':'UTF-8'}" checked="checked"/>
                <label for="{$elementId}" class="posti-label">
                    <div>
                        <span class="pickup-address-title">{$selectedPP.name|escape:'html':'UTF-8'}</span>
                        <small class="pickup-address">{$selectedPP.street_address|escape:'html':'UTF-8'}, {$selectedPP.postcode|escape:'html':'UTF-8'}, {$selectedPP.city|escape:'html':'UTF-8'}</small>
                    </div>
                </label>
            </div>
        </div>
    {/if}
    {foreach $pickupList as $pickup}
        {$isSelected = ($selectedId && $pickup->pickup_point_id == $selectedId)}
        <div class="card postishipping-pickup mb-0 pb-0 pr-0 pl-0 {if $isSelected}selected{/if}">
            <div class="posti-radio-wrapper clearfix">
                {$elementId = "posti_`$pickup->pickup_point_id`_`$uniqueIdSuffix`"}
                <input type="radio" name="selected_pickup_point_{$idReference}" id="{$elementId}" class="posti-radio" value="{$pickup->pickup_point_id|escape:'html':'UTF-8'}" data-point-type="{$pickup->point_type|default:''|escape:'html':'UTF-8'}" {if $isSelected}checked="checked"{/if}/>
                <label for="{$elementId}" class="posti-label">
                    <div>
                        <span class="pickup-address-title">{$pickup->name|escape:'html':'UTF-8'}</span>
                        <small class="pickup-address">{$pickup->street_address|escape:'html':'UTF-8'}, {$pickup->postcode|escape:'html':'UTF-8'}, {$pickup->city|escape:'html':'UTF-8'}</small>
                    </div>
                </label>
            </div>
        </div>
    {/foreach}
    {if $allowCustomAddress}
        <div class="card postishipping-pickup mb-0 pb-0 pr-0 pl-0 {if $isCustomSearch}selected{/if}">
            <div class="posti-radio-wrapper clearfix">
                {$elementId = "posti_other_`$uniqueIdSuffix`"}
                <input type="radio" name="selected_pickup_point_{$idReference}" id="{$elementId}" class="posti-radio" value="other" {if $isCustomSearch}checked="checked"{/if}/>
                <label for="{$elementId}" class="posti-label">
                    <div>
                        <span class="pickup-address-title">{l s='Other' d='Modules.Postishipping.Front'}</span>
                    </div>
                </label>
            </div>
        </div>
    {/if}
{/if}
{if $customSearchMessage}
    <p class="posti-custom-search-info mt-1 mb-0">{$customSearchMessage|escape:'html':'UTF-8'}</p>
{/if}
