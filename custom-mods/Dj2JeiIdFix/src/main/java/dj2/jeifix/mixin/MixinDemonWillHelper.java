/*
 * Dj2JeiIdFix - part of Divine Journey 2 Modern.
 * Licensed under the GNU General Public License v3.0; see the repository LICENSE.
 */
package dj2.jeifix.mixin;

import java.util.Locale;

import kport.modularmagic.common.integration.jei.helper.DemonWillHelper;
import kport.modularmagic.common.integration.jei.ingredient.DemonWill;
import net.minecraftforge.fml.relauncher.Side;
import net.minecraftforge.fml.relauncher.SideOnly;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

@SideOnly(Side.CLIENT)
@Mixin(value = DemonWillHelper.class, remap = false)
public abstract class MixinDemonWillHelper {

    @Inject(
        method = "getResourceId(Lkport/modularmagic/common/integration/jei/ingredient/DemonWill;)Ljava/lang/String;",
        at = @At("HEAD"), cancellable = true, remap = false)
    private void dj2jeifix$getResourceId(DemonWill ingredient, CallbackInfoReturnable<String> cir) {
        @SuppressWarnings("unchecked")
        String uniqueId = ((DemonWillHelper<DemonWill>) (Object) this).getUniqueId(ingredient);
        cir.setReturnValue(uniqueId == null ? "demon_will_unknown" : "demon_will_" + uniqueId.toLowerCase(Locale.ROOT));
    }
}
