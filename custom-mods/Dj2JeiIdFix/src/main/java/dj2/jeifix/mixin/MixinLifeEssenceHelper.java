/*
 * Dj2JeiIdFix - part of Divine Journey 2 Modern.
 * Licensed under the GNU General Public License v3.0; see the repository LICENSE.
 */
package dj2.jeifix.mixin;

import kport.modularmagic.common.integration.jei.helper.LifeEssenceHelper;
import kport.modularmagic.common.integration.jei.ingredient.LifeEssence;
import net.minecraftforge.fml.relauncher.Side;
import net.minecraftforge.fml.relauncher.SideOnly;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

@SideOnly(Side.CLIENT)
@Mixin(value = LifeEssenceHelper.class, remap = false)
public abstract class MixinLifeEssenceHelper {

    @Inject(
        method = "getResourceId(Lkport/modularmagic/common/integration/jei/ingredient/LifeEssence;)Ljava/lang/String;",
        at = @At("HEAD"), cancellable = true, remap = false)
    private void dj2jeifix$getResourceId(LifeEssence ingredient, CallbackInfoReturnable<String> cir) {
        cir.setReturnValue("lifeessence");
    }
}
