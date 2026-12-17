<div id="postishipping-wrapper-{$postiIdCarrier}" data-postishipping-wrapper>
	<div class="overlay" style="display:none;"><span class="overlay_inner"><i class="material-icons postishipping-spin">sync</i></span></div>

	<div class="col-sm postishipping posti-errors mb-1" style="{if !$error}display:none;{/if}"><div class="alert alert-danger"><p class="m-0 alert-danger">{$error|escape:'html':'UTF-8'}</p></div></div>

	<div class="col-sm postishipping-field mb-1">
		<p class="label postishipping-field-title">{l s='Pickup point' d='Modules.Postishipping.Front'}</p>
		<div class="postishipping-list" data-postishipping-cid="{$postiIdCarrier}"></div>
	</div>

	{if $allowCustomAddress}
		<div class="col-sm postishipping-custom-address mb-1" style="display:none;" data-postishipping-custom>
			<label for="postishipping-custom-address-{$postiIdCarrier}" class="posti-custom-title">{l s='Custom pickup address' d='Modules.Postishipping.Front'}</label>
			<textarea id="postishipping-custom-address-{$postiIdCarrier}" class="form-control posti-custom-input" rows="2" data-postishipping-custom-input></textarea>
			<small class="form-text text-muted">{l s='If none of your preferred pickup points are listed, fill in a custom address above and select another pickup point.' d='Modules.Postishipping.Front'} {l s='After entering, please wait for a while for the results to be received' d='Modules.Postishipping.Front'}.</small>
		</div>
	{/if}
</div>
