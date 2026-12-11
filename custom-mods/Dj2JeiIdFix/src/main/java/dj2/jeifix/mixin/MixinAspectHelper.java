/*
 * Dj2JeiIdFix - part of Divine Journey 2 Modern.
 * Licensed under the GNU General Public License v3.0; see the repository LICENSE.
 */
package dj2.jeifix.mixin;

import java.util.Locale;

import kport.modularmagic.common.integration.jei.helper.AspectHelper;
import net.minecraftforge.fml.relauncher.Side;
import net.minecraftforge.fml.relauncher.SideOnly;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;
import thaumcraft.api.aspects.AspectList;

@SideOnly(Side.CLIENT)
@Mixin(value = AspectHelper.class, remap = false)
public abstract class MixinAspectHelper {

    @Inject(
        method = "getResourceId(Lthaumcraft/api/aspects/AspectList;)Ljava/lang/String;",
        at = @At("HEAD"), cancellable = true, remap = false)
    private void dj2jeifix$getResourceId(AspectList ingredient, CallbackInfoReturnable<String> cir) {
        if (ingredient.size() == 0) {
            cir.setReturnValue("aspect_unknown");
            return;
        }
        @SuppressWarnings("unchecked")
        String uniqueId = ((AspectHelper<AspectList>) (Object) this).getUniqueId(ingredient);
        cir.setReturnValue(uniqueId == null ? "aspect_unknown" : "aspect_" + uniqueId.toLowerCase(Locale.ROOT));
    }
}
