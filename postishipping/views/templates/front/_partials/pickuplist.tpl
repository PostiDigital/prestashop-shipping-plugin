{* In custom address search "Other" is selected unless the saved pickup point is in the list *}
{$selectedId = null}
{if $selectedPP && (!$isCustomSearch || $foundSelectedInList)}
    {$selectedId = $selectedPP.pickup_point_id}
{/if}
{$showSelectedOutside = (!$isCustomSearch && !$foundSelectedInList && $selectedPP)}
{$hasOptions = (count($pickupList) > 0 || $showSelectedOutside)}

{if !$hasOptions}
    <p class="postishipping-no-points mb-0" data-postishipping-no-points>{l s='No pickup points were found. Check the address.' d='Modules.Postishipping.Front'}</p>
{else}
    {if $showType === 'menu'}
        <select class="form-control postishipping-pickup-select" name="selected_pickup_point_{$idReference}" aria-label="{l s='Pickup point' d='Modules.Postishipping.Front'}" data-postishipping-select>
            <option value="" {if !$selectedId && !$isCustomSearch}selected="selected"{/if}>- {l s='Select a pickup point' d='Modules.Postishipping.Front'} -</option>
            {if $showSelectedOutside}
                <option value="{$selectedPP.pickup_point_id|escape:'html':'UTF-8'}" selected="selected">{$selectedPP.name|escape:'html':'UTF-8'} ({$selectedPP.street_address|escape:'html':'UTF-8'})</option>
            {/if}
            {foreach $pickupList as $pickup}
                <option value="{$pickup->pickup_point_id|escape:'html':'UTF-8'}" data-point-type="{$pickup->point_type|default:''|escape:'html':'UTF-8'}" {if $selectedId && $pickup->pickup_point_id == $selectedId}selected="selected"{/if}>{$pickup->name|escape:'html':'UTF-8'} ({$pickup->street_address|escape:'html':'UTF-8'})</option>
            {/foreach}
            {if $allowCustomAddress}
                <option value="other" {if $isCustomSearch && !$selectedId}selected="selected"{/if}>{l s='Other' d='Modules.Postishipping.Front'}</option>
            {/if}
        </select>
    {else}
        <div class="postishipping-radio-list" role="radiogroup" aria-label="{l s='Pickup point' d='Modules.Postishipping.Front'}">
            {if $showSelectedOutside}
                {$elementId = "posti_`$selectedPP.pickup_point_id`_`$uniqueIdSuffix`"}
                <div class="postishipping-radio-option">
                    <input type="radio" name="selected_pickup_point_{$idReference}" id="{$elementId}" value="{$selectedPP.pickup_point_id|escape:'html':'UTF-8'}" checked="checked"/>
                    <label for="{$elementId}">{$selectedPP.name|escape:'html':'UTF-8'} ({$selectedPP.street_address|escape:'html':'UTF-8'})</label>
                </div>
            {/if}
            {foreach $pickupList as $pickup}
                {$elementId = "posti_`$pickup->pickup_point_id`_`$uniqueIdSuffix`"}
                <div class="postishipping-radio-option">
                    <input type="radio" name="selected_pickup_point_{$idReference}" id="{$elementId}" value="{$pickup->pickup_point_id|escape:'html':'UTF-8'}" data-point-type="{$pickup->point_type|default:''|escape:'html':'UTF-8'}" {if $selectedId && $pickup->pickup_point_id == $selectedId}checked="checked"{/if}/>
                    <label for="{$elementId}">{$pickup->name|escape:'html':'UTF-8'} ({$pickup->street_address|escape:'html':'UTF-8'})</label>
                </div>
            {/foreach}
            {if $allowCustomAddress}
                {$elementId = "posti_other_`$uniqueIdSuffix`"}
                <div class="postishipping-radio-option">
                    <input type="radio" name="selected_pickup_point_{$idReference}" id="{$elementId}" value="other" {if $isCustomSearch && !$selectedId}checked="checked"{/if}/>
                    <label for="{$elementId}">{l s='Other' d='Modules.Postishipping.Front'}</label>
                </div>
            {/if}
        </div>
    {/if}
    <small class="form-text text-muted postishipping-help">{l s='Choose one of pickup points close to the address you entered' d='Modules.Postishipping.Front'}</small>
{/if}
{if $customSearchMessage}
    <p class="postishipping-custom-search-info mt-1 mb-0">{$customSearchMessage|escape:'html':'UTF-8'}</p>
{/if}
