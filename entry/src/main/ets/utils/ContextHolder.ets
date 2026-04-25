import {Context} from '@kit.AbilityKit'

//context全局持有者，在应用启动时保存Context，后续任何地方都可以获取
export class ContextHolder{
  private static context:Context|null=null;

  //设置全局Context在EntryAbility中调用一次
  static setContext(context:Context):void{
    ContextHolder.context=context;
  }

  //获取全局Context
  static getContext():Context{
    if(!ContextHolder.context){
      throw new Error('Context未初始化，请在EntryAbility中调用');
    }
    return ContextHolder.context;
  }
}